# 24 — Peg Solitaire (one-dimensional, 7 holes)
let
  inherit (builtins) elemAt foldl' head;
  lib = import ../lib.nix;
  holes = 7;

  start = [ 1 1 1 0 1 1 1 ];

  middle = a: b: (a + b) / 2;

  jump = board: move:
    let
      from = elemAt move 0;
      to = elemAt move 1;
      mid = middle from to;
      valid =
        from >= 0 && from < holes && to >= 0 && to < holes
        && (to - from == 2 || from - to == 2)
        && elemAt board from == 1
        && elemAt board mid == 1
        && elemAt board to == 0;
    in
    if !valid then board
    else lib.setAt (lib.setAt (lib.setAt board from 0) mid 0) to 1;

  render = b: lib.join "" (map (x: if x == 1 then "X" else ".") b);
in rec {
  name = "peg-solitaire";
  summary = "Apply jumps on a seven-hole peg solitaire board.";

  play = moves:
    let
      step = st: m:
        let b = jump st.board m;
        in {
          board = b;
          frames = st.frames ++ [ "${toString (elemAt m 0)} -> ${toString (elemAt m 1)}   ${render b}  (${toString (lib.sum b)} pegs)" ];
        };
      final = foldl' step { board = start; frames = [ "start  ${render start}  (${toString (lib.sum start)} pegs)" ]; } moves;
      left = lib.sum final.board;
    in { inherit (final) board frames; inherit left; };

  demo =
    let r = play [ [ 1 3 ] [ 4 2 ] [ 6 4 ] ];
    in [ "== peg-solitaire ==" ] ++ r.frames
      ++ [ "${toString r.left} peg(s) left" ];
}
