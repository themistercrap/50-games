# 07 — Mastermind
let
  inherit (builtins) elemAt filter length;
  lib = import ../lib.nix;
  secret = [ 1 2 3 4 ];
in rec {
  name = "mastermind";
  summary = "Score four-colour guesses against a secret code with black and white pegs.";

  score = guess:
    let
      idxs = lib.range 0 (length secret - 1);
      exact = length (filter (i: elemAt secret i == elemAt guess i) idxs);
      colours = lib.unique secret;
      occurrences = xs: c: length (filter (x: x == c) xs);
      total = lib.sum (map (c: let a = occurrences secret c; b = occurrences guess c; in if a < b then a else b) colours);
    in { black = exact; white = total - exact; };

  play = guesses:
    let
      step = st: guess:
        let s = score guess;
        in {
          frames = st.frames
            ++ [ "${lib.join " " (map toString guess)}  ->  ${toString s.black} black, ${toString s.white} white" ];
          solved = s.black == 4;
        };
      final = lib.foldUntil (st: st.solved) step { frames = [ ]; solved = false; } guesses;
    in final;

  demo =
    let r = play [ [ 1 3 3 4 ] [ 1 2 4 3 ] [ 1 2 3 4 ] ];
    in [ "== mastermind ==" "Secret: 1 2 3 4" ] ++ r.frames
      ++ [ (if r.solved then "Cracked!" else "Not cracked.") ];
}
