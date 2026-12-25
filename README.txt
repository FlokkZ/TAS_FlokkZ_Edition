===============================================================================
 TAS_FlokkZ_Edition 1.2.0
 Unofficial extended version of "TAS - Recording Tool" 1.4.5 by chris1384
 Original: chris1384 | Plus addon: FlokkZ & Claude (AI)
===============================================================================

The recording tool itself was made by chris1384. This edition adds winding
during playback and a few helpers for mappers. It is not an official version, so
please do not report problems with it to chris1384. Up to version 1.1.0 it was
called TAS_Plus.

Original:      https://github.com/chris1384/mta-tas-dm
This edition:  https://github.com/FlokkZ/TAS_FlokkZ_Edition


-------------------------------------------------------------------------------
1. WHAT IS NEW
-------------------------------------------------------------------------------

  Winding during playback (arrow keys)
    Hold a key while watching a run, see chapter 4. The camera is recorded
    together with the run and shown the same way while winding.
    The keys are shown at the bottom of the screen during a playback.

  Shade under a dummy (N)
    Places a shade (object 3458) exactly under the car, with its position and
    rotation. Works on slopes and wallrides, too.
      N once            Lengthwise. The car lands near the start of the shade
                        and drives along it.
      N twice quickly   Crosswise.
    A shade in the other direction gets replaced, so there is only one per
    dummy.

  Guide line under a dummy (B)
    Places a bally (object 3437) as a thin line in the driving direction. Only
    its edge sticks out of the ground and it has no collisions, so you can
    drive over it.

  Hint in the editor
    The keys are shown above the dummy you are aiming at. To turn this off, set
    SHOW_HINT to false in shade_c.lua.

  Updates
    Admins are told about new versions, see chapter 6. The updater of the
    original was replaced, because it would remove the additions again.

Everything else works like in the original: all commands, settings and .tas
files. The camera is stored in an extra part at the end of the .tas file, which
the original ignores.


-------------------------------------------------------------------------------
2. INSTALLATION
-------------------------------------------------------------------------------

1. Copy the folder "TAS_FlokkZ_Edition" into the resources folder of your
   server:
   server/mods/deathmatch/resources/

2. If the original TAS or TAS_Plus is running, stop it first. They use the same
   commands:

      stop tas
      stop TAS_Plus

3. Type this into the server console, or as admin into the console in the game
   (F8):

      refresh
      aclrequest allow TAS_FlokkZ_Edition all
      start TAS_FlokkZ_Edition

   The second line is only needed for updates.

4. To start it with the server, add this line to mtaserver.conf:

      <resource src="TAS_FlokkZ_Edition" startup="1" protected="0" />


-------------------------------------------------------------------------------
3. SHADES AND GUIDE LINES
-------------------------------------------------------------------------------

1. Open the map editor and record a run. A dummy is a car that TAS shows in the
   editor: the preview while you aim at the recorded path, or one you placed
   with V.
2. Aim at the dummy with the crosshair or the cursor.
3. Press N for a shade or B for a guide line.

The objects are normal objects of your map. You can move and delete them like
any other object, and they are saved with the map.

The keys only react while you aim at a dummy in the editor. They do nothing
while you drive, test or type. Other tools can keep using N and B.

To change the keys, open shade_c.lua and edit SHADE_KEY and BALLY_KEY at the
top. An update overwrites this, so write your changes down.


-------------------------------------------------------------------------------
4. WINDING DURING PLAYBACK
-------------------------------------------------------------------------------

  Arrow left           Hold to wind back (0.75 x the driven speed)
  Arrow right          Hold to wind forward (1.5 x)
  Shift                Hold additionally to wind faster (3 x)

The playback continues from there after releasing the key. At the start and at
the end the car waits as long as you hold it. The keys do not steer or fire the
nitro during a playback.

Older recordings contain no camera. TAS remembers it while you watch them, save
them afterwards with /saver to keep it. Where no camera is known, it stays
behind the car while winding back. Runs saved on the server with /saverg do not
contain the camera.

Settings, stop the playback first:
  /tascvar playbackRewindSpeed 0.75     Speed of arrow left
  /tascvar playbackForwardSpeed 1.5     Speed of arrow right
  /tascvar playbackFastSpeed 3          Speed with Shift
  /tascvar playbackRewindKey num_4      Another key, also playbackForwardKey
                                        and playbackFastKey
  /tascvar playbackRewindCamera false   Use the camera of the game
  /tascvar recordCamera false           Do not remember the camera
  /tascvar playbackKeyHints false       Hide the keys on the screen
  /tascvar allowPlaybackRewinding false Turn winding off


-------------------------------------------------------------------------------
5. COMMANDS OF THE ORIGINAL (MOST IMPORTANT ONES)
-------------------------------------------------------------------------------

  /record              Start and stop a recording
  /playback            Play the recorded run
  /rsw  /rlw  /rdw     Save, load, delete a warp
  /resume [frame]      Continue the recording
  /saver [name]        Save the run to a file
  /loadr [name]        Load a run
  /tascvar show        Show all settings
  /tashelp             Show all commands
  Backspace            Hold to rewind while recording

Your runs from the original are not deleted. MTA keeps private files in one
folder per resource, so /loadr does not find them at first. Copy them on your
computer from the folder of the old resource to the one of
TAS_FlokkZ_Edition. Both are in MTA San Andreas/mods/deathmatch/priv/


-------------------------------------------------------------------------------
6. UPDATES
-------------------------------------------------------------------------------

The tool looks for a new version when it starts and once a day. If there is
one, admins see a message in the chat. Install it as admin with:

      /tasupdate

In the server console type it without the slash. The tool downloads the new
files and restarts itself. If the download fails, nothing is changed.


-------------------------------------------------------------------------------
7. LICENSE AND CREDITS
-------------------------------------------------------------------------------

  TAS - Recording Tool       chris1384 (client.lua, server.lua, lite)
  Plus addon                 FlokkZ & Claude, AI assistant by Anthropic
                             (shade_c.lua, update.lua, winding in client.lua)

MIT License, Copyright (c) 2023 chris1384. The full text is in LICENSE.txt.