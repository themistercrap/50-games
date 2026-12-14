# 09 — 2048
let
  inherit (builtins) elemAt foldl' filter head length tail;
  lib = import ../lib.nix;
  size = 4;

  merge = xs:
    if xs == [ ] then [ ]
    else if length xs >= 2 && elemAt xs 0 == elemAt xs 1
    then [ (elemAt xs 0 * 2) ] ++ merge (builtins.tail (builtins.tail xs))
    else [ (elemAt xs 0) ] ++ merge (builtins.tail xs);

  pad = xs: xs ++ lib.replicate (size - length xs) 0;

  left = row: pad (merge (filter (x: x != 0) row));
  right = row: lib.reverse (left (lib.reverse row));
  up = b: lib.transpose (map left (lib.transpose b));
  down = b: lib.transpose (map right (lib.transpose b));

  move = dir: b:
    if dir == "l" then map left b
    else if dir == "r" then map right b
    else if dir == "u" then up b
    else if dir == "d" then down b
    else b;

  addTile = b:
    let
      flatIdx = lib.indexOf true (lib.flatten (map (r: map (x: x == 0) r) b));
    in
    if flatIdx == null then b
    else lib.setAt b (flatIdx / size) (lib.setAt (elemAt b (flatIdx / size)) (flatIdx - (flatIdx / size) * size) 2);

  render = b: lib.join "\n" (map (r: lib.join " " (map (x: if x == 0 then "." else toString x) r)) b);
in rec {
  name = "2048";
  summary = "Slide and merge tiles on a 4x4 board, with a deterministic new tile after each move.";

  start = [
    [ 2 2 0 0 ]
    [ 0 0 0 0 ]
    [ 0 0 0 0 ]
    [ 0 0 0 0 ]
  ];

  play = moves:
    let
      step = st: dir:
        let b = addTile (move dir st.board);
        in {
          board = b;
          frames = st.frames ++ [ "move '${dir}'\n${render b}" ];
        };
      final = foldl' step { board = start; frames = [ "start\n${render start}" ]; } moves;
      score = lib.sum (lib.flatten final.board);
    in { inherit (final) board frames; inherit score; };

  demo =
    let r = play (lib.chars "llurdurl");
    in [ "== 2048 ==" ] ++ r.frames ++ [ "Tile sum: ${toString r.score}" ];
}
