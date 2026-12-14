# 02 — Connect Four
let
  inherit (builtins) elemAt foldl' length;
  lib = import ../lib.nix;
  w = 7;
  h = 6;
  empty = " ";
  dirs = [ [ 1 0 ] [ 0 1 ] [ 1 1 ] [ 1 (-1) ] ];
in rec {
  name = "connect-four";
  summary = "Drop discs into a 6x7 grid and check four-in-a-row.";

  start = lib.grid w h (_: _: empty);

  cell = b: x: y:
    if x < 0 || x >= w || y < 0 || y >= h then null else elemAt (elemAt b y) x;

  drop = b: col: disc:
    let
      y = lib.last (builtins.filter (r: cell b col r == empty) (lib.range 0 (h - 1)));
    in lib.setAt b y (lib.setAt (elemAt b y) col disc);

  four = b: x: y:
    let c = cell b x y;
    in c != null && c != empty && builtins.any
      (d:
        let
          line = lib.range 0 3;
          cells = map (i: cell b (x + i * elemAt d 0) (y + i * elemAt d 1)) line;
        in builtins.all (v: v == c) cells)
      dirs;

  hasFour = b:
    let pts = lib.flatten (lib.grid w h (x: y: [ x y ]));
    in builtins.any (p: four b (elemAt p 0) (elemAt p 1)) pts;

  full = b: builtins.all (r: builtins.all (c: c != empty) r) b;

  render = b: lib.join "\n" (map (r: lib.join "" r) b) + "\n" + lib.join "" (map toString (lib.range 0 (w - 1)));

  play = moves:
    let
      step = st: col:
        if st.over then st
        else
          let
            b = drop st.board col st.turn;
            won = hasFour b;
            over = won || full b;
            winner = if won then st.turn else if full b then "draw" else null;
          in {
            board = b;
            turn = if st.turn == "X" then "O" else "X";
            inherit over winner;
            frames = st.frames ++ [ "${st.turn} drops in column ${toString col}\n${render b}" ];
          };
      final = foldl' step { board = start; turn = "X"; over = false; winner = null; frames = [ ]; } moves;
    in { inherit (final) board winner frames; };

  demo =
    let r = play [ 0 1 0 1 0 1 0 ];
    in [ "== connect-four ==" ] ++ r.frames
      ++ [ (if r.winner == null then "No winner yet" else "Winner: ${r.winner}") ];
}
