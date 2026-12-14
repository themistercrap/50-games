# 10 — Conway's Game of Life
let
  inherit (builtins) elemAt length;
  lib = import ../lib.nix;
  w = 8;
  h = 6;
  alive = "#";
  dead = ".";

  start = map lib.chars [
    "........"
    "..#....."
    "...#...."
    ".###...."
    "........"
    "........"
  ];

  at = b: x: y:
    if x < 0 || x >= w || y < 0 || y >= h then dead else elemAt (elemAt b y) x;

  neighbours = b: x: y:
    let
      dx = [ (-1) 0 1 ];
      dy = [ (-1) 0 1 ];
      cells = lib.flatten (map (a: map (c: [ (x + a) (y + c) ]) dy) dx);
      notSelf = builtins.filter (p: !(elemAt p 0 == x && elemAt p 1 == y)) cells;
      count = lib.count (p: at b (elemAt p 0) (elemAt p 1) == alive) notSelf;
    in count;

  next = b:
    lib.grid w h (x: y:
      let n = neighbours b x y; here = at b x y;
      in if here == alive then (if n == 2 || n == 3 then alive else dead)
         else (if n == 3 then alive else dead));

  render = b: lib.join "\n" (map (r: lib.join "" r) b);
in rec {
  name = "game-of-life";
  summary = "Evolve a glider through four generations of Conway's Game of Life.";

  play = generations:
    let
      step = st: _:
        let b = next st.board;
        in { board = b; frames = st.frames ++ [ "generation ${toString (st.gens + 1)}\n${render b}" ]; gens = st.gens + 1; };
      final = lib.foldUntil (st: st.gens == generations) step
        { board = start; gens = 0; frames = [ "generation 0\n${render start}" ]; }
        (lib.range 1 generations);
    in final;

  demo = (play 4).frames;
}
