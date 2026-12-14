# 05 — Hangman
let
  inherit (builtins) foldl' length;
  lib = import ../lib.nix;
  word = "nixos";
  maxMisses = 6;
in rec {
  name = "hangman";
  summary = "Reveal a hidden word one letter at a time, with six lives.";

  letters = lib.chars word;

  render = guessed:
    lib.join " " (map (c: if lib.elem c guessed then c else "_") letters);

  play = guesses:
    let
      step = st: g:
        if st.over then st
        else
          let
            hit = lib.elem g letters;
            guessed = st.guessed ++ [ g ];
            misses = if hit then st.misses else st.misses + 1;
            solved = lib.all (c: lib.elem c guessed) letters;
            over = solved || misses >= maxMisses;
            result = if solved then "won" else if misses >= maxMisses then "lost" else null;
          in {
            inherit guessed misses over result;
            frames = st.frames
              ++ [ "guess '${g}': ${if hit then "hit" else "miss"}  ${render guessed}  (${toString misses}/${toString maxMisses} misses)" ];
          };
      final = lib.foldUntil (st: st.over) step
        { guessed = [ ]; misses = 0; over = false; result = null; frames = [ "Word: ${render [ ]} (${toString (length letters)} letters)" ]; }
        guesses;
    in { inherit (final) result frames; };

  demo =
    let r = play (lib.chars "zxqaeions");
    in [ "== hangman ==" ] ++ r.frames
      ++ [ (if r.result == "won" then "You saved the word!" else "Out of lives.") ];
}
