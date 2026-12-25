# TAS_FlokkZ_Edition

**Extended by FlokkZ, made together with Claude (AI)**

Unofficial extended version of [TAS - Recording Tool](https://github.com/chris1384/mta-tas-dm) 1.4.5 by **chris1384** for MTA:SA. It can wind back and forward during playback and has extra helpers for mappers. Up to version 1.1.0 it was called TAS_Plus.

All commands, settings and `.tas` files of the original work as usual. Please report problems with this edition here and not to chris1384.

## Winding during playback

Hold a key while you watch a run:

| Key | What it does |
| --- | --- |
| **Arrow left** | Winds back. |
| **Arrow right** | Winds forward. |
| **Shift** in addition | Winds faster in both directions. |

- The playback continues from there after you release the key.
- The camera is recorded together with the run and shown the same way while winding.
- The keys are shown at the bottom of the screen during a playback and light up when pressed. Hide them with `/tascvar playbackKeyHints false`.
- Older recordings contain no camera. TAS remembers it while you watch them, save them afterwards with `/saver` to keep it.
- Speeds and keys can be changed, see [README.txt](README.txt), chapter 4.

## Shades and guide lines in the map editor

Aim at a TAS dummy in the map editor and press a key:

| Key | What it does |
| --- | --- |
| **N** | Places a shade exactly under the car, lengthwise. The car lands near the start of the shade and drives along it. |
| **N** twice quickly | Places the shade crosswise. |
| **B** | Places a bally as a thin guide line in the driving direction. It has no collisions, so you can drive over it. |

- Position and rotation are taken from the car, so it also works on slopes and wallrides.
- The objects are normal objects of your map and are saved with it.
- The keys only react while you aim at a dummy, so other tools can keep using them.
- The keys are shown above the dummy you are aiming at.
- New versions are announced to admins and installed with `/tasupdate`. The updater of the original was replaced, because it would remove the additions again.

A dummy is a car that TAS shows in the editor: the preview while you aim at a recorded path, or one you placed with **V**.

## Installation

1. Download `TAS_FlokkZ_Edition.zip` from the [latest release](https://github.com/FlokkZ/TAS_FlokkZ_Edition/releases/latest).
2. Extract the folder `TAS_FlokkZ_Edition` into `server/mods/deathmatch/resources/`.
3. If the original TAS or TAS_Plus is running, stop it first, because they use the same commands: `stop tas` or `stop TAS_Plus`
4. Type this into the server console, or as admin into the console in the game (F8):

```
refresh
aclrequest allow TAS_FlokkZ_Edition all
start TAS_FlokkZ_Edition
```

The `aclrequest` line is only needed for updates. Everything else, including how to keep your old runs, is explained in [README.txt](README.txt).

Not intended for cheating. TAS is made for showing maps and for mapping.

## Credits

- Original: [chris1384](https://github.com/chris1384/mta-tas-dm)
- Plus addon (winding, shades, guide lines, updates): FlokkZ & Claude (AI assistant by Anthropic)

MIT License, Copyright (c) 2023 chris1384, see [LICENSE.txt](LICENSE.txt).