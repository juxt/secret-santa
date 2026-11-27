#!/usr/bin/env bash
# Lean: say anything, prove anything true. Someone has to write the proof.
# Needs ../../lean-santa built (lake build), which takes hours and ~27 GB.
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/../../lean-santa" || { echo "Needs ../lean-santa next to this repo."; exit 1; }
echo "\$ lean Santa.lean"
lake env lean "$HERE/Santa.lean" 2>&1 | grep -v 'has local changes' | sed 's/^/  /'
