# 12 — Minesweeper
let
  inherit (builtins) elemAt;
  lib = import ../lib.nix;
  w = 5;
  h = 5;
  mines = [ [ 0 0 ] [ 3 1 ] [ 1 3 ] [ 4 4 ] ];
  isMine = x: y: lib.any (m: elemAt m 0 == x && elemAt m 1 == y) mines;

  neighbours = x: y:
    let
      dx = [ (-1) 0 1 ];
      dy = [ (-1) 0 1 ];
      cells = lib.flatten (map (a: map (c: [ (x + a) (y + c) ]) dy) dx);
      inside = builtins.filter (p:
        elemAt p 0 >= 0 && elemAt p 0 < w && elemAt p 1 >= 0 && elemAt p 1 < h
        && !(elemAt p 0 == 0 && elemAt p 1 == 0)) cells;
    in lib.count (p: isMine (elemAt p 0) (elemAt p 1)) inside;

  cell = x: y:
    if isMine x y then "*" else toString (neighbours x y);
in rec {
  name = "minesweeper";
  summary = "Reveal a cell in a 5x5 minefield and inspect its neighbourhood.";

  solution = lib.join "\n" (map (r: lib.join " " r)
    (lib.grid w h (x: y: cell x y)));

  reveal = x: y:
    let
      n = neighbours x y;
      hit = isMine x y;
      neighboursList = lib.grid 3 3 (dx: dy: let nx = x + dx - 1; ny = y + dy - 1;
        in if nx < 0 || nx >= w || ny < 0 || ny >= h then " " else cell nx ny);
    in {
      inherit hit n;
      frames = [
        "Board solution:"
        solution
        "Reveal (${toString x},${toString y}): ${if hit then "BOOM — a mine!" else "${toString n} neighbouring mine(s)"}"
        "Zoom:"
        (lib.join "\n" (map (r: lib.join " " r) neighboursList))
      ];
    };

  play = x: y: (reveal x y).frames;

  demo =
    let r = reveal 2 2;
    in [ "== minesweeper ==" ] ++ r.frames;
}
