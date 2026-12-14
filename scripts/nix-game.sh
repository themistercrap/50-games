#!/usr/bin/env bash
# Print the demo transcript of one pure-Nix game.
# Usage: scripts/nix-game.sh 03-nim
set -euo pipefail
cd "$(dirname "$0")/.."

if [ $# -ne 1 ]; then
  echo "usage: $0 <game-file>" >&2
  echo "example: $0 03-nim" >&2
  exit 1
fi

game="nix/games/$1.nix"
if [ ! -f "$game" ]; then
  echo "no such game: $1" >&2
  echo "available:" >&2
  ls nix/games | sed 's/\.nix$//' | sed 's/^/  /' >&2
  exit 1
fi

nix eval --raw --expr "builtins.concatStringsSep \"\\n\" (import ./$game).demo"
