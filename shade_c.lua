--[[
		* TAS_FlokkZ_Edition - Shade and guide line addon by FlokkZ & Claude (AI), not part of the original TAS by chris1384
		* aim at a TAS dummy in the editor and press N: once = lengthwise, twice quickly = crosswise
		* press B: places a bally as a guide line, pointing where the dummy points
]]

local SHADE_KEY = "n"
local DOUBLE_TIME = 300 -- ms in which a second press counts as a double press
local AIM_PIXELS = 120 -- how close to the dummy you have to aim

local SHADE_MODEL = 3458
local SHADE_SURFACE = 1.528 -- height of the driving surface above the object center
local SHADE_HALF_LENGTH = 20.2
local SHADE_END_MARGIN = 6 -- lengthwise: distance from the dummy to the near end of the shade

local BALLY_KEY = "b"
local BALLY_MODEL = 3437
local BALLY_HALF_WIDTH = 1.342
local BALLY_VISIBLE = 0.065 -- how far the edge of the bally sticks out of the driving surface

local SAME_PLACE = 0.1

local SHOW_HINT = true -- show the keys above the dummy you are aiming at

-- // Everything that can be read in the game
local TEXT = {
	credit = "Plus addon by #FFAAFFFlokkZ ##& #FFAAFFClaude (AI)",
	start = "Aim at a dummy in the editor: $$N ##= shade, $$N twice ##= crosswise, $$B ##= guide line.",
	hint = {"#FF6464N #FFFFFFShade", "#FF6464N twice #FFFFFFShade crosswise", "#FF6464B #FFFFFFGuide line"},
	lengthwise = "lengthwise",
	crosswise = "crosswise",
	shadePlaced = "Shade placed $$%s ##under the dummy!",
	shadeExists = "There already is a $$%s ##shade here!",
	ballyPlaced = "Bally placed as a $$guide line ##under the dummy!",
	ballyExists = "There already is a $$bally ##here!",
	tooFar = "The dummy is too far away!",
}

local pressTimer, pressedCar
local swallowRelease = {}
local pending = {} -- objects requested from the editor
local focusedEdit

addEventHandler("onClientGUIFocus", root, function()
	local guiType = getElementType(source)
	if guiType == "gui-edit" or guiType == "gui-memo" then focusedEdit = source end
end)

addEventHandler("onClientGUIBlur", root, function()
	if source == focusedEdit then focusedEdit = nil end
end)

local function prompt(text)
	getTASData("prompt")(text, 255, 100, 100)
end

-- // Loaded after client.lua, so this comes right below the start message of the original
addEventHandler("onClientResourceStart", resourceRoot, function()
	local settings = getTASData("settings")
	if not settings.startPrompt then return end
	prompt(TEXT.credit)
	if settings.enableEditorMode and getResourceFromName("editor_main") then prompt(TEXT.start) end
end)

-- // Only while mapping: not while testing, driving or typing
local function isMapping()
	if not getTASData("settings").enableEditorMode or getPedOccupiedVehicle(localPlayer) then return false end
	local editor = getResourceFromName("editor_main")
	if not editor or getResourceState(editor) ~= "running" then return false end
	return getElementDimension(localPlayer) == exports["editor_main"]:getWorkingDimension() and getCameraTarget() ~= localPlayer
end

local function isTyping()
	return isMTAWindowActive() or guiGetInputEnabled() or (isElement(focusedEdit) and guiGetVisible(focusedEdit)) or false
end

local function isDummy(vehicle)
	return vehicle == getTASData("var").editor_dummy_client or string.find(getElementID(vehicle) or "", "^TAS:Dummy") ~= nil
end

local function findAimedDummy()
	local width, height = guiGetScreenSize()
	local aimX, aimY = width / 2, height / 2
	if isCursorShowing() then
		local x, y = getCursorPosition()
		aimX, aimY = x * width, y * height
	end

	local dimension = getElementDimension(localPlayer)
	local best, bestDistance = nil, AIM_PIXELS ^ 2
	for _, vehicle in ipairs(getElementsByType("vehicle", root, true)) do
		if getElementDimension(vehicle) == dimension and isDummy(vehicle) then
			local sX, sY = getScreenFromWorldPosition(getElementPosition(vehicle))
			if sX then
				local distance = (sX - aimX) ^ 2 + (sY - aimY) ^ 2
				if distance < bestDistance then
					best, bestDistance = vehicle, distance
				end
			end
		end
	end
	return best
end

-- // Hint above the dummy. Searching ten times a second is enough
local hintDummy
local hintCheckedAt = 0
addEventHandler("onClientRender", root, function()
	if not SHOW_HINT then return end
	local now = getTickCount()
	if now - hintCheckedAt > 100 then
		hintCheckedAt = now
		hintDummy = isMapping() and not isTyping() and findAimedDummy() or nil
	end
	if not isElement(hintDummy) then return end
	local x, y = getScreenFromWorldPosition(getElementPosition(hintDummy))
	if not x then return end
	for i, line in ipairs(TEXT.hint) do
		local top = y - 95 + (i - 1) * 15
		dxDrawText((line:gsub("#%x%x%x%x%x%x", "")), x + 1, top + 1, x + 1, top + 1, 0xFF000000, 1, "default-bold", "center", "top")
		dxDrawText(line, x, top, x, top, 0xFFFFFFFF, 1, "default-bold", "center", "top", false, false, false, true)
	end
end)

-- // Rotation math, order is always "ZXY"
local function axesFromRotation(rx, ry, rz)
	rx, ry, rz = math.rad(rx), math.rad(ry), math.rad(rz)
	local sx, cx, sy, cy, sz, cz = math.sin(rx), math.cos(rx), math.sin(ry), math.cos(ry), math.sin(rz), math.cos(rz)
	return {cz * cy - sz * sx * sy, cy * sz + cz * sx * sy, -cx * sy},
		{-cx * sz, cz * cx, sx},
		{cz * sy + cy * sz * sx, sz * sy - cz * cy * sx, cx * cy}
end

local function rotationFromAxes(right, forward, up)
	local rx = math.asin(math.max(-1, math.min(1, forward[3])))
	local ry, rz
	if math.abs(forward[3]) > 0.99999 then
		ry, rz = 0, math.atan2(right[2], right[1])
	else
		ry, rz = math.atan2(-right[3], up[3]), math.atan2(-forward[1], forward[2])
	end
	return math.deg(rx), math.deg(ry), math.deg(rz)
end

local function getPlacement(car, across)
	local right, forward, up = axesFromRotation(car.rx, car.ry, car.rz)
	local depth = car.baseDistance + SHADE_SURFACE
	local x, y, z = car.x - up[1] * depth, car.y - up[2] * depth, car.z - up[3] * depth

	-- // The long side of the shade is its X axis
	if not across then
		-- // The dummy lands near the start and then drives along the shade
		local shift = SHADE_HALF_LENGTH - SHADE_END_MARGIN
		x, y, z = x + forward[1] * shift, y + forward[2] * shift, z + forward[3] * shift
		right, forward = forward, {-right[1], -right[2], -right[3]}
	end
	local rx, ry, rz = rotationFromAxes(right, forward, up)
	return {x = x, y = y, z = z, rx = rx, ry = ry, rz = rz, longSide = right, model = SHADE_MODEL}
end

-- // The driving surface below the dummy: a driving car sits lower in its suspension than the base distance says
local function findSurface(car, up)
	local x, y, z = car.x, car.y, car.z
	local reach = car.baseDistance + 1
	local endX, endY, endZ = x - up[1] * reach, y - up[2] * reach, z - up[3] * reach
	local ignored
	for _ = 1, 10 do
		local hit, hitX, hitY, hitZ, element, normalX, normalY, normalZ = processLineOfSight(x, y, z, endX, endY, endZ,
			true, false, false, true, false, false, false, false, ignored)
		if not hit then break end
		if not (isElement(element) and getElementType(element) == "object" and getElementModel(element) == BALLY_MODEL) then
			if normalX * up[1] + normalY * up[2] + normalZ * up[3] < 0.7 then break end
			return hitX, hitY, hitZ, {normalX, normalY, normalZ}
		end
		-- // Look through guide lines that are already there
		ignored = element
		x, y, z = hitX - up[1] * 0.01, hitY - up[2] * 0.01, hitZ - up[3] * 0.01
	end
	return car.x - up[1] * car.baseDistance, car.y - up[2] * car.baseDistance, car.z - up[3] * car.baseDistance, up
end

-- // The bally is a pillar (long side = Z axis): lay it down on its narrow side, so only a thin line is visible
local function getBallyPlacement(car)
	local _, forward, carUp = axesFromRotation(car.rx, car.ry, car.rz)
	local x, y, z, up = findSurface(car, carUp)

	-- // Driving direction along the surface
	local slope = forward[1] * up[1] + forward[2] * up[2] + forward[3] * up[3]
	local fx, fy, fz = forward[1] - up[1] * slope, forward[2] - up[2] * slope, forward[3] - up[3] * slope
	local length = math.sqrt(fx * fx + fy * fy + fz * fz)
	fx, fy, fz = fx / length, fy / length, fz / length

	-- // X axis = up, Y axis = left, Z axis = backwards (the dark end of the texture is behind the dummy)
	local left = {up[2] * fz - up[3] * fy, up[3] * fx - up[1] * fz, up[1] * fy - up[2] * fx}
	local rx, ry, rz = rotationFromAxes(up, left, {-fx, -fy, -fz})
	local depth = BALLY_HALF_WIDTH - BALLY_VISIBLE
	return {x = x - up[1] * depth, y = y - up[2] * depth, z = z - up[3] * depth,
		rx = rx, ry = ry, rz = rz, model = BALLY_MODEL, noCollisions = true}
end
local function findObject(place)
	local dimension = getElementDimension(localPlayer)
	for _, object in ipairs(getElementsByType("object")) do
		if getElementModel(object) == place.model and getElementDimension(object) == dimension then
			local x, y, z = getElementPosition(object)
			if getDistanceBetweenPoints3D(place.x, place.y, place.z, x, y, z) < SAME_PLACE then
				return object
			end
		end
	end
end

-- // The editor only saves a rotation that has been reported to it, the same goes for the collisions
local function onObjectCreated()
	if getElementType(source) ~= "object" then return end
	local x, y, z = getElementPosition(source)
	for i, place in ipairs(pending) do
		if getElementModel(source) == place.model and getDistanceBetweenPoints3D(place.x, place.y, place.z, x, y, z) < SAME_PLACE then
			setElementRotation(source, place.rx, place.ry, place.rz, "ZXY")
			triggerServerEvent("syncProperty", localPlayer, "rotation", {getElementRotation(source, "ZYX")}, source)
			if place.noCollisions then
				triggerServerEvent("syncProperty", localPlayer, "collisions", "false", source)
			end
			table.remove(pending, i)
			break
		end
	end
	if #pending == 0 then
		removeEventHandler("onClientElementCreate", root, onObjectCreated)
	end
end

local function createObjectInEditor(place)
	if #pending == 0 then
		addEventHandler("onClientElementCreate", root, onObjectCreated)
	end
	table.insert(pending, place)
	exports["editor_main"]:doCreateElement("object", "editor_main", {
		position = {place.x, place.y, place.z},
		rotation = {place.rx, place.ry, place.rz},
		model = place.model,
	}, false)
end

local function placeBally(car)
	local place = getBallyPlacement(car)
	if findObject(place) then return prompt(TEXT.ballyExists) end
	createObjectInEditor(place)
	prompt(TEXT.ballyPlaced)
end

local function placeShade(car, across)
	if not isMapping() then return end
	local place = getPlacement(car, across)
	local direction = across and TEXT.crosswise or TEXT.lengthwise

	-- // One shade per dummy: one in the other direction gets replaced
	local existing = findObject(place)
	if existing then
		local axis, long = getElementMatrix(existing)[1], place.longSide
		if math.abs(axis[1] * long[1] + axis[2] * long[2] + axis[3] * long[3]) > 0.7 then
			return prompt(TEXT.shadeExists:format(direction))
		end
	else
		existing = findObject(getPlacement(car, not across))
	end
	if existing then
		triggerServerEvent("doDestroyElement", existing, true)
	end

	createObjectInEditor(place)
	prompt(TEXT.shadePlaced:format(direction))
end

-- // Low priority: other tools using the same key go first
addEventHandler("onClientKey", root, function(key, state)
	if key ~= SHADE_KEY and key ~= BALLY_KEY then return end

	if not state then
		if swallowRelease[key] then -- AMT reacts to releasing N
			swallowRelease[key] = nil
			cancelEvent()
		end
		return
	end

	if wasEventCancelled() or isTyping() or not isMapping() then return end

	if key == SHADE_KEY and pressTimer then
		killTimer(pressTimer)
		pressTimer = nil
		cancelEvent()
		swallowRelease[key] = true
		return placeShade(pressedCar, true)
	end

	local vehicle = findAimedDummy()
	if not vehicle then return end -- not aiming at a dummy, the key belongs to other tools
	cancelEvent()
	swallowRelease[key] = true

	local baseDistance = getElementDistanceFromCentreOfMassToBaseOfModel(vehicle)
	if not baseDistance then return prompt(TEXT.tooFar) end

	-- // Remember the values, the preview dummy is gone as soon as its key is released
	local x, y, z = getElementPosition(vehicle)
	local rx, ry, rz = getElementRotation(vehicle, "ZXY")
	local car = {x = x, y = y, z = z, rx = rx, ry = ry, rz = rz, baseDistance = baseDistance}
	if key == BALLY_KEY then return placeBally(car) end
	pressedCar = car
	pressTimer = setTimer(function()
		pressTimer = nil
		placeShade(pressedCar, false)
	end, DOUBLE_TIME, 1)
end, true, "low")
