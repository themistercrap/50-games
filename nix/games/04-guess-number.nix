# 04 — Guess the Number
let
  lib = import ../lib.nix;
in rec {
  name = "guess-the-number";
  summary = "A binary-search player guesses a secret number between 1 and 100.";

  play = target:
    let
      step = st:
        if st.found then st
        else
          let
            mid = (st.lo + st.hi) / 2;
            found = mid == target;
            hint = if mid < target then "higher" else "lower";
          in {
            inherit found;
            lo = if mid < target then mid + 1 else st.lo;
            hi = if mid > target then mid - 1 else st.hi;
            guesses = st.guesses + 1;
            frames = st.frames
              ++ [ "guess #${toString (st.guesses + 1)}: ${toString mid} -> ${if found then "correct!" else hint}" ];
          };
      final = lib.foldUntil (st: st.found) (st: _: step st)
        { lo = 1; hi = 100; found = false; guesses = 0; frames = [ ]; }
        (lib.range 1 10);
    in final;

  demo =
    let r = play 42;
    in [ "== guess-the-number ==" "Secret: 42" ] ++ r.frames
      ++ [ "Found in ${toString r.guesses} guesses" ];
}
