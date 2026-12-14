# 17 — Lights Out
let
  inherit (builtins) elemAt;
  lib = import ../lib.nix;
  n = 3;

  start = [
    [ 1 1 0 ]
    [ 1 0 1 ]
    [ 0 1 1 ]
  ];

  at = b: x: y:
    if x < 0 || x >= n || y < 0 || y >= n then 0 else elemAt (elemAt b y) x;

  press = b: p:
    let
      x = elemAt p 0;
      y = elemAt p 1;
      toggle = c: 1 - c;
    in lib.grid n n (cx: cy:
      if (cx == x && cy == y)
         || (cx == x - 1 && cy == y) || (cx == x + 1 && cy == y)
         || (cx == x && cy == y - 1) || (cx == x && cy == y + 1)
      then toggle (at b cx cy) else at b cx cy);

  apply = b: presses: lib.foldUntil (st: false) (st: p: press st p) b presses;

  lit = b: lib.sum (lib.flatten b);

  render = b: lib.join "\n" (map (r: lib.join " " (map toString r)) b);
in rec {
  name = "lights-out";
  summary = "Press cells to toggle crosses of lights and try to switch them all off.";

  play = presses:
    let
      step = st: p:
        let b = press st.board p;
        in {
          board = b;
          frames = st.frames
            ++ [ "press (${toString (elemAt p 0)},${toString (elemAt p 1)}) — ${toString (lit b)} light(s) on\n${render b}" ];
        };
      final = lib.foldUntil (st: lit st.board == 0) step
        { board = start; frames = [ "start — ${toString (lit start)} light(s) on\n${render start}" ]; }
        presses;
    in final;

  demo =
    let r = play [ [ 0 0 ] [ 1 1 ] [ 2 2 ] [ 0 2 ] [ 2 0 ] ];
    in [ "== lights-out ==" ] ++ r.frames
      ++ [ (if lit r.board == 0 then "All lights out!" else "Lights still on: ${toString (lit r.board)}") ];
}
