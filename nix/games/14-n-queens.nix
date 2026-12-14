# 14 — N-Queens
let
  inherit (builtins) elemAt filter head length tail;
  lib = import ../lib.nix;
  n = 8;

  abs = x: if x < 0 then -x else x;

  safe = placed: row: col:
    lib.all
      (i:
        let c = elemAt placed i;
        in c != col && abs (row - i) != abs (col - c))
      (lib.range 0 (length placed - 1));

  solve = placed: row:
    if row == n then placed
    else
      let
        try = cols:
          if cols == [ ] then null
          else
            let
              result = solve (placed ++ [ (head cols) ]) (row + 1);
            in if result != null then result else try (tail cols);
      in try (filter (c: safe placed row c) (lib.range 0 (n - 1)));

  solution = solve [ ] 0;

  render = queens:
    lib.join "\n" (map (r: lib.join " " (map (c: if c == queens.${toString r} then "Q" else ".") (lib.range 0 (n - 1))))
      (lib.range 0 (n - 1)));
in rec {
  name = "n-queens";
  summary = "Place eight queens on a chessboard with backtracking.";

  demo = [
    "== n-queens =="
    "Queens (one column per row): ${lib.join " " (map toString solution)}"
    (render (builtins.listToAttrs (map (r: { name = toString r; value = elemAt solution r; }) (lib.range 0 (n - 1)))))
  ];
}
