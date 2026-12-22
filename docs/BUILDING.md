# Building MarioKartWorldiOS

From your own game file to an app on your iPhone.

## What you need

| | |
| --- | --- |
| **Mac** | Apple silicon, macOS 27.2 or later, about 110 GB free besides the game file |
| **Xcode** | 27.2 or 27.3, with its iOS platform (Xcode › Settings › Components) |
| **Tools** | [Homebrew](https://brew.sh), Python 3.12 or later |
| **iPhone** | iPhone 18 or later or iPhone Duo, iOS 27.2 or later, about 30 GB free, Developer Mode on |
| **Game** | Mario Kart World, title ID `0400C3F00006E000`, from your own console |
| **Version** | **1.8.0** (`v917504`). The frame-timing change is for this version |
| **Keys** | `prod.keys` from your own console |

This port was built from a single file that holds the whole game at 1.8.0. Put yours in a folder with nothing else in it, and give the scripts the folder, not the file.

## 1. Get the tools

```sh
sudo xcode-select -s /Applications/Xcode.app
xcodebuild -downloadComponent MetalToolchain
brew install xcodegen zstd

git clone https://github.com/ibuhs/MarioKartWorldiOS.git
cd MarioKartWorldiOS
tools/setup.sh
```

`setup.sh` downloads NX 18 into `nx18/` at commit `2be7b615`, applies the three patches, and makes a Python environment inside that folder. If your `python3` is older than 3.12, name a newer one: `PYTHON=/opt/homebrew/bin/python3 tools/setup.sh`.

`tools/test.sh` runs the engine tests for this port's changes. It needs no game files. Two of them fail on NX 18's own commit too, for other games' profiles (`test_entry_forms` and `test_index_is_current`); the script says so and goes on.

## 2. Build

```sh
tools/build.sh ~/Games/MarioKartWorld ~/Games/prod.keys
```

The result is `local/MarioKartWorld.ipa`, 22.7 GB and not signed. On an M5 Max with the game already unpacked it took 22 minutes, half of that for the shaders.

The log ends with a red line saying that 1.8.0 is not the version NX 18's profile was made on. That is expected.

## 3. Sign and install

The app needs two entitlements, because the game uses more memory and address space than iOS gives an app by default:

- **Increased Memory Limit**
- **Extended Virtual Addressing**

With a paid Apple Developer account, make an App ID with both, then a development profile for it and your phone:

```sh
IDENTITY="Apple Development: Your Name" \
PROFILE=~/Downloads/mariokartworld.mobileprovision \
BUNDLE_ID=com.example.mariokartworld \
DEVICE=<id from: xcrun devicectl list devices> \
tools/sign.sh
```

Leave `DEVICE` out to sign without installing. Use a cable, and keep the phone unlocked until it is done: a large install to a locked phone can stop halfway. Over a cable it took under three minutes. Delete `local/signed` afterwards to get 23 GB back.

With AltStore, SideStore or another sideloading tool, use the IPA as it is and see NX 18's notes on the [Increased Memory Limit](https://github.com/kencalx/NX18#increased-memory-limit).

## 4. Play

The first start prepares the graphics behind a progress screen, about half a minute on an iPhone Duo. Connect a controller before you start, or use the touch controls.

## Testing on a Mac

```sh
tools/build.sh ~/Games/MarioKartWorld ~/Games/prod.keys mac
```

It prints the command that starts the game in a window. The game used up to 10.3 GB of memory on a Mac. Don't run the Mac version while an iPhone build of the game is going.

## When something goes wrong

| What you see | What to do |
| --- | --- |
| `setup.sh` stops at a patch | Delete the `nx18` folder and run it again. The patches fit commit `2be7b615` only |
| The build stops and names the Metal compiler | Select Xcode 27.2 or 27.3 with `xcode-select`, and install the Metal toolchain (step 1) |
| `frame step ... skipped: 0 matching functions` | The game is not 1.8.0 or the first release |
| iOS closes the game | An entitlement is missing. Check the profile for both from step 3 |
| 30 FPS | The phone is hot: the engine holds 30 then. Let it cool |
| `No space left on device` while signing | Unpacking needs about 23 GB beside the IPA. Delete `local/signed` from an earlier try |

Still stuck? **[Ask on Discord](https://discord.gg/Y5zKSrMETU)**.
