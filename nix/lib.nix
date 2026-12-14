# Small helpers shared by the pure-Nix games.
with builtins;
rec {
  # [ a b ] inclusive
  range = a: b: if a > b then [ ] else genList (i: a + i) (b - a + 1);

  replicate = n: x: genList (_: x) n;

  chars = s: genList (i: substring i 1 s) (stringLength s);

  join = sep: concatStringsSep sep;

  sum = foldl' (a: b: a + b) 0;

  count = p: xs: length (filter p xs);

  any = p: xs: length (filter p xs) > 0;

  elem = x: xs: builtins.elem x xs;

  all = p: xs: length (filter p xs) == length xs;

  at = xs: i: elemAt xs i;

  setAt = xs: i: v: genList (j: if j == i then v else elemAt xs j) (length xs);

  swap = xs: i: j:
    let a = at xs i; b = at xs j; in setAt (setAt xs i b) j a;

  reverse = xs: genList (i: at xs (length xs - 1 - i)) (length xs);

  last = xs: at xs (length xs - 1);

  init = xs: genList (i: at xs i) (length xs - 1);

  head = xs: builtins.head xs;

  tail = xs: builtins.tail xs;

  flatten = foldl' (a: b: a ++ b) [ ];

  unique = foldl' (acc: x: if elem x acc then acc else acc ++ [ x ]) [ ];

  indexOf = x: xs:
    let hits = filter (i: at xs i == x) (range 0 (length xs - 1));
    in if hits == [ ] then null else head hits;

  # rows: list of lists. One space between cells, newline between rows.
  table = rows: concatStringsSep "\n" (map (r: concatStringsSep " " (map toString r)) rows);

  # rows: list of lists. No separator, newline between rows.
  tableRaw = rows: concatStringsSep "\n" (map (r: join "" (map toString r)) rows);

  grid = w: h: f: genList (y: genList (x: f x y) w) h;

  transpose = rows:
    genList (x: genList (y: at (at rows y) x) (length (head rows))) (length rows);

  # fold that stops as soon as the state satisfies `stop`, returning the state.
  foldUntil = stop: f: init: xs:
    foldl' (st: x: if stop st then st else f st x) init xs;
}
