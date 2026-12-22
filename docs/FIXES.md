# How Mario Kart World 1.8.0 was brought to the iPhone

What was changed, why, and how it was checked. The changes are in [patches/](../patches), made against [NX 18](https://github.com/kencalx/NX18) commit `2be7b615` (its `x3-preview` branch).

| | |
| --- | --- |
| Game | Mario Kart World, `0400C3F00006E000`, 1.8.0 (`v917504`), main build `D00E4F399E411D06` |
| Engine | Nintendo's own, with NVN2 graphics |
| Starting point | NX 18's profile for the first release (v0). NX 18 derives the one for 1.8.0 from it during the build |

**Contents:** [1 Frame timing](#1-frame-timing-in-180) · [2 Shared fixes](#2-fixes-shared-with-other-games) · [What was tested](#what-was-tested) · [Known issues](#known-issues)

## 1. Frame timing in 1.8.0

- **Symptom:** the build of 1.8.0 reported that the frame-step change was skipped, with no matching function. Without it the game moves on by a fixed step per picture, so late pictures mean a slower race.
- **Cause:** NX 18 recognises the function that chooses the frame interval by its fingerprint. The update moved it to `main+0x69cbb0`, signs its return address, which puts everything after that 4 bytes further on, and has a new way of choosing the interval for its automatic mode.
- **Fix:** a second fingerprint, with the two places moved by those 4 bytes. The fields the change reads and writes are the same in both versions, and so is the code it puts in.
- **Checked by:** reading both functions side by side, and the build reporting a match (implementation 2 of 2). In a race on a busy Mac, with hundreds of late frames, game time ran at 0.95 to 1.01 of real time. On the iPhone it was 0.994 to 1.005.
- **Patch:** [0003](../patches/0003-mario-kart-world-1.8.0.patch)

## 2. Fixes shared with other games

Patches 0001 and 0002 are the same in every NX 18 port made this way: built-in cheats, which this game has none of, and the engine fixes from [HogwartsiOS](https://github.com/ibuhs/HogwartsiOS) (clear Opus voices, no white flashes from pixels outside a lowered view or from leftover data in new textures). Mario Kart World was not tested without them.

## What was tested

- **On a Mac:** the title, the menus, character, kart and cup selection, a three-lap Grand Prix race to its results, the loading of the next race, and starting again from the save.
- **On an iPhone Duo:** one session of 8 minutes with a controller. Its figures are in the [README](../README.md#performance).
- **Not tested:** Knockout Tour, Battle, local multiplayer, online play, and the touch controls.

## Known issues

- **30 FPS on a hot phone.** At iOS's second heat level NX 18 holds the game at 30 FPS until the phone has cooled down.
- **One saving is missing in 1.8.0.** NX 18 makes the game's worker threads give way less often to save power. That change is tied to the first release's addresses and does nothing here.
