# 01 — Tic-tac-toe
let
  inherit (builtins) all any elemAt foldl' head;
  lib = import ../lib.nix;
in rec {
  name = "tic-tac-toe";
  summary = "Play out a scripted tic-tac-toe game and detect the winner.";

  start = lib.replicate 9 " ";
  wins = [ [ 0 1 2 ] [ 3 4 5 ] [ 6 7 8 ] [ 0 3 6 ] [ 1 4 7 ] [ 2 5 8 ] [ 0 4 8 ] [ 2 4 6 ] ];

  winner = board:
    let
      winLine = w:
        let c = elemAt board (head w);
        in c != " " && all (i: elemAt board i == c) w;
      won = builtins.filter winLine wins;
    in
    if won != [ ] then elemAt board (head (head won))
    else if any (x: x == " ") board then null
    else "draw";

  render = board:
    lib.join "\n" (map (r: lib.join " | " r)
      (lib.grid 3 3 (x: y: elemAt board (y * 3 + x))));

  play = moves:
    let
      step = st: m:
        if st.result != null then st
        else
          let
            board = lib.setAt st.board m st.turn;
            result = winner board;
          in {
            inherit board result;
            turn = if st.turn == "X" then "O" else "X";
            frames = st.frames ++ [ "${st.turn} plays ${toString m}\n${render board}" ];
          };
      final = foldl' step { board = start; turn = "X"; result = null; frames = [ ]; } moves;
      outcome =
        if final.result == null then "unfinished"
        else if final.result == "draw" then "draw"
        else "${final.result} wins";
    in { inherit (final) board frames; inherit outcome; };

  demo =
    let r = play [ 0 3 1 4 2 ];
    in [ "== tic-tac-toe ==" ] ++ r.frames ++ [ "Result: ${r.outcome}" ];
}
