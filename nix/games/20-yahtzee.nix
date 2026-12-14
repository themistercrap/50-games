# 20 — Yahtzee scoring
let
  inherit (builtins) elemAt filter head length;
  lib = import ../lib.nix;
  roll = [ 6 6 6 6 2 ];

  occurrences = c: length (filter (x: x == c) roll);
  sumOf = c: c * occurrences c;
  hasN = n: lib.any (c: occurrences c >= n) [ 1 2 3 4 5 6 ];
  fullHouse = lib.any (c: occurrences c == 3) [ 1 2 3 4 5 6 ] && lib.any (c: occurrences c == 2) [ 1 2 3 4 5 6 ];
  smallStraight =
    let
      has = c: occurrences c > 0;
      runs = [ [ 1 2 3 4 ] [ 2 3 4 5 ] [ 3 4 5 6 ] ];
    in lib.any (r: lib.all has r) runs;
  yahtzee = hasN 5;
in rec {
  name = "yahtzee";
  summary = "Score one Yahtzee roll in every category.";

  scores = {
    aces = sumOf 1;
    twos = sumOf 2;
    threes = sumOf 3;
    fours = sumOf 4;
    fives = sumOf 5;
    sixes = sumOf 6;
    threeOfAKind = if hasN 3 then lib.sum roll else 0;
    fourOfAKind = if hasN 4 then lib.sum roll else 0;
    fullHouse = if fullHouse then 25 else 0;
    smallStraight = if smallStraight then 30 else 0;
    largeStraight = if lib.all (c: occurrences c == 1) [ 1 2 3 4 5 ] || lib.all (c: occurrences c == 1) [ 2 3 4 5 6 ] then 40 else 0;
    yahtzee = if yahtzee then 50 else 0;
    chance = lib.sum roll;
  };

  demo = [
    "== yahtzee =="
    "Roll: ${lib.join " " (map toString roll)}"
    "aces: ${toString scores.aces}"
    "twos: ${toString scores.twos}"
    "threes: ${toString scores.threes}"
    "fours: ${toString scores.fours}"
    "fives: ${toString scores.fives}"
    "sixes: ${toString scores.sixes}"
    "three of a kind: ${toString scores.threeOfAKind}"
    "four of a kind: ${toString scores.fourOfAKind}"
    "full house: ${toString scores.fullHouse}"
    "small straight: ${toString scores.smallStraight}"
    "large straight: ${toString scores.largeStraight}"
    "yahtzee: ${toString scores.yahtzee}"
    "chance: ${toString scores.chance}"
  ];
}
