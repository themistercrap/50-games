# 25 — Simon Says
let
  inherit (builtins) elemAt;
  lib = import ../lib.nix;
  sequence = [ "red" "green" "blue" "yellow" "red" "green" ];
in rec {
  name = "simon";
  summary = "Repeat an ever-growing colour sequence back to Simon.";

  take = n: xs: builtins.genList (i: elemAt xs i) n;

  play = presses:
    let
      step = st: i:
        let
          need = take (i + 1) sequence;
          got = take (i + 1) presses;
          ok = need == got;
        in {
          over = !ok;
          frames = st.frames
            ++ [ "round ${toString (i + 1)}: flash ${lib.join " " need} — you ${lib.join " " got} ${if ok then "✓" else "✗"}" ];
        };
      final = lib.foldUntil (st: st.over) step
        { over = false; frames = [ "Simon flashes: ${lib.join " " sequence}" ]; }
        (lib.range 0 (builtins.length sequence - 1));
    in { inherit (final) frames over; };

  demo =
    let r = play sequence;
    in [ "== simon ==" ] ++ r.frames
      ++ [ (if r.over then "Wrong colour — game over." else "Perfect memory!") ];
}
