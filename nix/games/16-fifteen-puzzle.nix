# 16 — Fifteen Puzzle (8-puzzle)
let
  inherit (builtins) elemAt foldl' length;
  lib = import ../lib.nix;

  solved = [ 1 2 3 4 5 6 7 8 0 ];
  adjacent = a: b:
    let
      ra = a / 3; ca = a - ra * 3;
      rb = b / 3; cb = b - rb * 3;
    in (ra == rb && (ca - cb == 1 || cb - ca == 1))
       || (ca == cb && (ra - rb == 1 || rb - ra == 1));

  slide = b: tile:
    let
      from = lib.indexOf tile b;
      blank = lib.indexOf 0 b;
    in if from == null || !(adjacent from blank) then b
       else lib.setAt (lib.setAt b from 0) blank tile;

  render = b: lib.join "\n" (map (r: lib.join " " (map (x: if x == 0 then " " else toString x) r))
    (lib.grid 3 3 (x: y: elemAt b (y * 3 + x))));
in rec {
  name = "fifteen-puzzle";
  summary = "Scramble and solve a 3x3 sliding-tile puzzle.";

  play = moves:
    let
      step = st: tile:
        let b = slide st.board tile;
        in {
          board = b;
          frames = st.frames ++ [ "slide ${toString tile}\n${render b}" ];
        };
      final = foldl' step { board = solved; frames = [ "start\n${render solved}" ]; } moves;
      won = final.board == solved;
    in { inherit (final) board frames; inherit won; };

  demo =
    let r = play [ 8 7 4 5 5 4 7 8 ];
    in [ "== fifteen-puzzle ==" ] ++ r.frames
      ++ [ (if r.won then "Solved!" else "Still scrambled.") ];
}
