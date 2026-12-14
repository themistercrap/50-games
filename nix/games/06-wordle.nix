# 06 — Wordle
let
  inherit (builtins) elemAt foldl' length;
  lib = import ../lib.nix;
  secret = "nixos";
in rec {
  name = "wordle";
  summary = "Score five-letter guesses against a secret word (G/Y/.).";

  score = guess:
    let
      s = lib.chars secret;
      g = lib.chars guess;
      idxs = lib.range 0 (length s - 1);
      isGreen = i: elemAt g i == elemAt s i;
      counts0 = foldl'
        (acc: i:
          if isGreen i then acc
          else acc // { ${elemAt s i} = (acc.${elemAt s i} or 0) + 1; })
        { } idxs;
      result = foldl'
        (st: i:
          if isGreen i then st // { marks = st.marks ++ [ "G" ]; }
          else
            let
              c = elemAt g i;
              have = st.counts.${c} or 0;
            in
            if have > 0 then {
              marks = st.marks ++ [ "Y" ];
              counts = st.counts // { ${c} = have - 1; };
            } else st // { marks = st.marks ++ [ "." ]; })
        { marks = [ ]; counts = counts0; } idxs;
    in lib.join "" result.marks;

  play = guesses:
    let
      step = st: guess:
        let marks = score guess;
        in {
          inherit marks;
          solved = marks == "GGGGG";
          frames = st.frames ++ [ "${guess}  ${marks}" ];
        };
      final = lib.foldUntil (st: st.solved) step { frames = [ ]; solved = false; marks = ""; } guesses;
    in { inherit (final) frames solved; };

  demo =
    let r = play [ "crane" "nixos" ];
    in [ "== wordle ==" "Secret word has five letters" ] ++ r.frames
      ++ [ (if r.solved then "Solved!" else "Not solved.") ];
}
