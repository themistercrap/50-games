# 13 — Sudoku (4x4)
let
  inherit (builtins) elemAt filter foldl' head length tail;
  lib = import ../lib.nix;
  n = 4;

  puzzle = [
    [ 1 0 0 4 ]
    [ 0 4 1 0 ]
    [ 0 1 4 0 ]
    [ 4 0 0 1 ]
  ];

  row = b: r: elemAt b r;
  valid = b: r: c: v:
    !(lib.any (i: elemAt (row b r) i == v) (lib.range 0 (n - 1)))
    && !(lib.any (i: elemAt (row b i) c == v) (lib.range 0 (n - 1)))
    && !(lib.any (i:
      let br = (r / 2) * 2; bc = (c / 2) * 2;
          rr = br + i / 2; cc = bc + (i - (i / 2) * 2);
      in elemAt (row b rr) cc == v) (lib.range 0 3));

  render = b: lib.join "\n" (map (r: lib.join " " (map toString r)) b);

  solve = b:
    let
      empties = filter (p: elemAt (row b (elemAt p 0)) (elemAt p 1) == 0)
        (lib.flatten (lib.grid n n (x: y: [ y x ])));
    in
    if empties == [ ] then b
    else
      let
        p = head empties;
        r = elemAt p 0;
        c = elemAt p 1;
        candidates = filter (v: valid b r c v) (lib.range 1 n);
        try = vals:
          if vals == [ ] then null
          else
            let
              v = head vals;
              next = lib.setAt b r (lib.setAt (row b r) c v);
              result = solve next;
            in if result != null then result else try (tail vals);
      in try candidates;
in rec {
  name = "sudoku";
  summary = "Solve a 4x4 Sudoku with backtracking in pure Nix.";

  demo =
    let
      solution = solve puzzle;
    in [ "== sudoku ==" "Puzzle:" (render puzzle) "Solution:" (render solution) ];
}
