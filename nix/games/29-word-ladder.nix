# 29 — Word Ladder
let
  inherit (builtins) elemAt head length tail;
  lib = import ../lib.nix;
  dictionary = [ "cold" "cord" "card" "ward" "warm" "worm" "word" "wood" ];
  start = "cold";
  target = "warm";

  differsByOne = a: b:
    lib.count (i: elemAt (lib.chars a) i != elemAt (lib.chars b) i) (lib.range 0 (builtins.stringLength a - 1)) == 1;

  neighbours = word: builtins.filter (w: differsByOne word w) dictionary;

  bfs = visited: queue:
    if queue == [ ] then null
    else
      let
        item = head queue;
        word = elemAt item 0;
        path = elemAt item 1;
      in
      if word == target then path
      else
        let
          nexts = builtins.map (w: [ w (path ++ [ w ]) ]) (neighbours word);
          fresh = builtins.filter (n: !(lib.elem (elemAt n 0) visited)) nexts;
          visited' = visited ++ builtins.map (n: elemAt n 0) fresh;
        in bfs visited' (tail queue ++ fresh);

  solution = bfs [ start ] [ [ start [ start ] ] ];
in rec {
  name = "word-ladder";
  summary = "Change one letter at a time from COLD to WARM with breadth-first search.";

  play = _: solution;

  demo = [
    "== word-ladder =="
    "Dictionary: ${lib.join " " dictionary}"
    "Ladder (${toString (length solution)} words): ${lib.join " -> " solution}"
  ];
}
