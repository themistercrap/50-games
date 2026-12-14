# Evaluates every pure-Nix game and validates its demo transcript.
# Run with: nix-instantiate --eval --strict --json nix/check.nix
let
  inherit (builtins) attrNames filter isList isString length map readDir toJSON;
  files = filter (n: builtins.match ".*\\.nix" n != null) (attrNames (readDir ./games));
  games = map (f: import (./games + "/${f}")) files;
  info = map (g: {
    inherit (g) name summary;
    ok = isList g.demo && length g.demo > 0 && builtins.all isString g.demo;
    lines = length g.demo;
  }) games;
  bad = filter (g: !g.ok) info;
in
if bad != [ ] then
  throw "invalid Nix game demos: ${toJSON (map (g: g.name) bad)}"
else
  info
