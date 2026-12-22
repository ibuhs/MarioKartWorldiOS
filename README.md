<div align="center">

<img src="assets/banner.svg" alt="MarioKartWorldiOS: Mario Kart World, native on iPhone" width="100%">

<br>

[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?logo=discord&logoColor=white)](https://discord.gg/Y5zKSrMETU)
![Platform](https://img.shields.io/badge/platform-iOS%2027.2-black?logo=apple)
![CPU](https://img.shields.io/badge/CPU-native%20ARM64-blue)
![Graphics](https://img.shields.io/badge/graphics-Metal%204-orange)
![iPhone Duo](https://img.shields.io/badge/iPhone%20Duo-54%20FPS%20warm%2C%2030%20hot-brightgreen)
![Version](https://img.shields.io/badge/game-1.8.0-e4572e)

**The Nintendo Switch 2 version of Mario Kart World, as a native iPhone app.**<br>
The game's own ARM64 code, drawn with Metal, at version 1.8.0.

[Build it](docs/BUILDING.md) · [What was changed](docs/FIXES.md) · [Discord](https://discord.gg/Y5zKSrMETU) · [Tears of the Kingdom](https://github.com/ibuhs/TearsOfTheKingdomiOS) · [Breath of the Wild](https://github.com/ibuhs/BreathOfTheWildiOS) · [Stray](https://github.com/ibuhs/StrayiOS) · [More native iOS ports](https://github.com/ibuhs/NativeiOSPorts)

</div>

---

The Switch 2 and the iPhone both run ARM64. [NX 18](https://github.com/kencalx/NX18) uses that: it rewrites the few instructions iOS refuses, stands in for the console's system, and draws the game with Metal. NX 18 already knew the first release of Mario Kart World. This repository carries its frame timing over to **1.8.0**, and adds the tools and steps to build, sign and install it.

> [!IMPORTANT]
> **Bring your own copy of the game.** There is no game code, art, sound or key in this repository. You build the app on your Mac from the game you dumped from your own console. Don't share the app you build: it contains your copy of the game.

## At a glance

| | |
| --- | --- |
| 🏁 **Frame rate** | About 54 FPS on a warm iPhone Duo, a steady 30 on a hot one |
| ⏱️ **Game speed** | Stays at real time when frames come late |
| ✨ **Shaders** | All 11,601 are translated on your Mac, not on the phone |
| 🕹️ **Controls** | Game controllers (played with an 8BitDo SN30 Pro), and NX 18's touch controls |
| 💾 **Memory** | 4.2 GB at most in the session below |
| 📦 **App size** | 22.7 GB |

## Performance

The first session on an iPhone Duo, 8 minutes, with a controller. The phone was already hot when the game was opened. It did not crash:

| Stretch | Phone | Average | Dropped frames |
| --- | --- | --- | --- |
| Minutes 2 to 4 | hot, then warm | **29.8 FPS** | 18 of 5,400 |
| Minutes 5 and 6 | warm (heat level 1) | **54.1 FPS** | 334 of 6,600 |
| Minutes 7 and 8 | hot (heat level 2) | **30.0 FPS** | 4 of 3,600 |

- **Hot:** NX 18 itself holds the game at 30 FPS at the second heat level, and lets go once the phone has cooled down. The two warm minutes include a few seconds of that hold.
- **Picture:** in the warm minutes NX 18 also asked the game's own dynamic resolution for a lower resolution, because the phone had been hot.
- **First start:** the graphics pipelines were prepared behind a progress screen in 33 seconds.
- **Game speed:** 0.994 to 1.005 of real time throughout.

## What was changed

Written up in **[docs/FIXES.md](docs/FIXES.md)**.

| | Problem | Cause | Patch |
| --- | --- | --- | --- |
| 1 | NX 18's frame timing did not take hold in 1.8.0 | The update moved the function it changes, and altered its start | [0003](patches/0003-mario-kart-world-1.8.0.patch) |
| 2 | Clear voices, no stray white pixels | Engine fixes shared by all these ports | [0002](patches/0002-shared-engine-fixes.patch) |

### The frame timing, in short

The game picks how long each picture stays up, and moves its world on by that much. NX 18 tells it the time a frame really took, so a late frame doesn't slow the race down. It finds the place by the shape of the function around it, and in 1.8.0 that shape is different. Now it knows both.

## Getting started

**You need**

- an Apple silicon Mac on macOS 27.2 or later, with Xcode 27.2 or 27.3, [Homebrew](https://brew.sh) and Python 3.12 or later
- an iPhone 18 or later or an iPhone Duo, on iOS 27.2 or later (played on the Duo)
- your own dump of the game at **1.8.0**, and your console's `prod.keys`
- about 110 GB free on the Mac besides the game file, and 30 GB on the phone

```sh
brew install xcodegen zstd
git clone https://github.com/ibuhs/MarioKartWorldiOS.git
cd MarioKartWorldiOS

# get NX 18 and apply the patches
tools/setup.sh

# build local/MarioKartWorld.ipa
tools/build.sh ~/Games/MarioKartWorld ~/Games/prod.keys
```

Then sign and install it with your own Apple account. **[The build guide](docs/BUILDING.md)** has every step, the two entitlements the app needs, and what to do when something goes wrong.

## How it works

```mermaid
flowchart LR
  subgraph Mac["On your Mac"]
    A["Your game at 1.8.0"] --> B["Rewriter<br/>replaces what iOS refuses,<br/>ties game time to real time"]
    A --> C["Shader translator<br/>11,601 shaders to Metal"]
    B --> D["Signed app"]
    C --> D
  end
  subgraph Phone["On your iPhone"]
    D --> E["The game's own ARM64 code"]
    E --> F["System stand-in<br/>files, users, sound, input"]
    E --> G["NVN2 graphics on Metal 4"]
  end
```

| Part | Approach |
| --- | --- |
| **CPU** | The game's own machine code, run directly. Nothing is emulated and no JIT is needed |
| **GPU** | The Switch 2's NVN2 graphics calls are carried out with Metal; shaders are translated ahead of time |
| **System** | Reimplemented by NX 18: files, accounts, sound, input, fonts |

There are no cheats: no public list has any for this game.

## In this repository

| Path | What it is |
| --- | --- |
| [patches/](patches) | Three patches for NX 18, applied in order |
| [tools/](tools) | `setup.sh`, `build.sh`, `sign.sh` and `test.sh` |
| [docs/BUILDING.md](docs/BUILDING.md) | From a new Mac to the starting line |
| [docs/FIXES.md](docs/FIXES.md) | What was changed, why, and how it was checked |
| `nx18/`, `local/` | The engine and your private builds. Ignored by git |

## Community

Questions, builds and other ports: **[join the Discord](https://discord.gg/Y5zKSrMETU)**. Found a bug? Open an issue with your device, the mode and track you were on, and the log from the in-game menu › **Share log**.

## Credits

- **[NX 18](https://github.com/kencalx/NX18)** by kencalx and contributors: the engine this port runs on, and the Mario Kart World profile it starts from.
- **[NXNative](https://github.com/seedds/nxnative)** by seedds and contributors: the project NX 18 is built on.

## License

The patches change NX 18, which is under the MIT License. They are offered under the same terms, and its [notice](third-party/NX18-LICENSE) is included.

Mario Kart is a trademark of Nintendo, and the game belongs to Nintendo. This is an unofficial fan project. It is not affiliated with or endorsed by Nintendo or Apple.
