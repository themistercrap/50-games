# 30 — Dice Poker
let
  inherit (builtins) elemAt filter length;
  lib = import ../lib.nix;
  roll = [ 5 5 5 2 2 ];

  occurrences = c: length (filter (x: x == c) roll);
  has = n: lib.any (c: occurrences c >= n) [ 1 2 3 4 5 6 ];
  pairs = length (filter (c: occurrences c >= 2) [ 1 2 3 4 5 6 ]);
  trips = length (filter (c: occurrences c >= 3) [ 1 2 3 4 5 6 ]);
  isStraight = lib.all (c: occurrences c == 1) [ 1 2 3 4 5 ] || lib.all (c: occurrences c == 1) [ 2 3 4 5 6 ];
  fullHouse = has 3 && pairs == 2;
in rec {
  name = "dice-poker";
  summary = "Score one five-dice poker hand and find its best category.";

  category =
    if has 5 then "five of a kind"
    else if has 4 then "four of a kind"
    else if fullHouse then "full house"
    else if isStraight then "straight"
    else if has 3 then "three of a kind"
    else if pairs >= 2 then "two pair"
    else if pairs == 1 then "one pair"
    else "nothing";

  score =
    if has 5 then 50
    else if has 4 then 40
    else if fullHouse then 35
    else if isStraight then 30
    else if has 3 then 25
    else if pairs >= 2 then 20
    else if pairs == 1 then 10
    else 0;

  demo = [
    "== dice-poker =="
    "Roll: ${lib.join " " (map toString roll)}"
    "Category: ${category}"
    "Score: ${toString score}"
  ];
}
