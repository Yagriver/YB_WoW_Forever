#!/bin/bash
# Builds the PC and Steam Deck zips from the repository.
# Usage: bash tools/package.sh <out dir> <EasyController dir> [<Controller Forever addons dir> <ControllerForever.lua>]
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; OUT="$1"; EC="$2"; CFDIR="$3"; CFSV="$4"
V=$(grep "^## Version" "$ROOT/addon/YagriverBinds/YagriverBinds.toc" | sed 's/.*: *//')
T=$(mktemp -d)
mkdir -p "$T/pc" "$T/deck"
cp -r "$ROOT/addon/YagriverBinds" "$ROOT/addon/!YBTaint" "$ROOT/addon/install_pc.bat" "$ROOT/addon/LEEME.txt" "$T/pc/"
cp -r "$ROOT/addon/YagriverBinds" "$ROOT/deck/install.sh" "$ROOT/deck/LEEME_DECK.txt" "$ROOT/deck/icons" \
      "$ROOT/deck/wow_forever_druid_neptune_v6.vdf" "$ROOT/deck/wow_forever_druid_neptune_v7.vdf" "$T/deck/"
[ -n "$CFDIR" ] && cp -r "$CFDIR"/ControllerForever* "$T/deck/"
[ -n "$CFSV" ] && cp "$CFSV" "$T/deck/ControllerForever.lua"
[ -n "$EC" ] && cp -r "$EC" "$T/deck/EasyController" && rm -rf "$T/deck/EasyController"/.git "$T/deck/EasyController"/.github
rm -f "$OUT/YB_${V}_PC.zip" "$OUT/YB_${V}_SteamDeck.zip"
(cd "$T/pc" && zip -qr "$OUT/YB_${V}_PC.zip" .)
(cd "$T/deck" && zip -qr "$OUT/YB_${V}_SteamDeck.zip" .)
rm -rf "$T"
ls -la "$OUT"/YB_${V}_*.zip
