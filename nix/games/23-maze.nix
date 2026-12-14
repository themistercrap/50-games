# 23 — Maze
let
  inherit (builtins) elemAt head tail;
  lib = import ../lib.nix;

  level = [
    "#######"
    "#S....#"
    "#.###.#"
    "#...#.#"
    "###.#.#"
    "#...#E#"
    "#######"
  ];

  rows = builtins.length level;
  cols = builtins.stringLength (head level);
  atChar = x: y: builtins.substring x 1 (elemAt level y);

  find = c:
    head (lib.flatten (lib.flatten (lib.grid cols rows (x: y: if atChar x y == c then [ [ x y ] ] else [ ]))));

  start = find "S";
  end = find "E";
  same = a: b: elemAt a 0 == elemAt b 0 && elemAt a 1 == elemAt b 1;
  open = p:
    let x = elemAt p 0; y = elemAt p 1;
    in x >= 0 && x < cols && y >= 0 && y < rows && atChar x y != "#";

  neighbours = p:
    let
      ds = [ [ 1 0 ] [ (-1) 0 ] [ 0 1 ] [ 0 (-1) ] ];
      all = builtins.map (d: [ (elemAt p 0 + elemAt d 0) (elemAt p 1 + elemAt d 1) ]) ds;
    in builtins.filter open all;

  bfs = visited: queue:
    if queue == [ ] then null
    else
      let
        item = head queue;
        p = elemAt item 0;
        path = elemAt item 1;
      in
      if same p end then path
      else
        let
          nexts = builtins.map (n: [ n (path ++ [ n ]) ]) (neighbours p);
          fresh = builtins.filter (n: !(lib.any (v: same v (elemAt n 0)) visited)) nexts;
          visited' = visited ++ builtins.map (n: elemAt n 0) fresh;
        in bfs visited' (tail queue ++ fresh);

  solution = bfs [ start ] [ [ start [ start ] ] ];

  render = path:
    lib.join "\n" (builtins.map (r: lib.join "" r) (lib.grid cols rows (x: y:
      let p = [ x y ];
      in if lib.any (q: same p q) path then "*"
         else if atChar x y == "S" || atChar x y == "E" then atChar x y
         else if atChar x y == "#" then "#" else " ")));
in rec {
  name = "maze";
  summary = "Solve a 7x7 maze with breadth-first search and draw the shortest path.";

  demo = [
    "== maze =="
    "Maze:"
    (lib.join "\n" level)
    "Shortest path (${toString (builtins.length solution)} cells):"
    (render solution)
  ];
}
