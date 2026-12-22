#!/bin/bash
# tools/build.sh <folder with your game at 1.8.0> <prod.keys> [iphone|mac]
# The result is local/MarioKartWorld.ipa (unsigned), or for mac the command that starts the test version.
set -euo pipefail
[ $# -ge 2 ] || { sed -n '2,3p' "$0"; exit 1; }
abs() { (cd "$(dirname "$1")" && echo "$PWD/$(basename "$1")"); }
game=$(abs "$1"); keys=$(abs "$2"); target=${3:-iphone}
cd "$(dirname "$0")/.."; root=$PWD
[ -f nx18/.mkw-patched ] || { echo "run tools/setup.sh first"; exit 1; }
mkdir -p local
common=("$game" -k "$keys" --title-id 0400C3F00006E000 -p v917504 --app-name "Mario Kart World" --work-dir "$root/local/build" --progress lines)
cd nx18; export PATH="$PWD/.venv/bin:$PATH"
case $target in
  iphone) python scripts/build_ipa_from_nsp.py "${common[@]}" --platform ios --device iphone -o "$root/local/MarioKartWorld.ipa" ;;
  mac) python scripts/build_ipa_from_nsp.py "${common[@]}" --platform mac; echo "Start it with the command above" ;;
  *) echo "unknown target: $target"; exit 1 ;;
esac
