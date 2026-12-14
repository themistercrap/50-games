#!/usr/bin/env bash
# List all games in the repo.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "Nix games (30):"
ls nix/games | sed 's/\.nix$//' | sed 's/^/  /'
echo
echo "C games (20):"
ls c/*.c | xargs -n1 basename | sed 's/\.c$//' | sed 's/^/  /'
