# 08 — Rock, Paper, Scissors
let
  lib = import ../lib.nix;
  beats = a: b:
    (a == "rock" && b == "scissors")
    || (a == "paper" && b == "rock")
    || (a == "scissors" && b == "paper");
  rounds = [
    { you = "rock"; cpu = "scissors"; }
    { you = "paper"; cpu = "scissors"; }
    { you = "scissors"; cpu = "paper"; }
    { you = "rock"; cpu = "paper"; }
    { you = "scissors"; cpu = "scissors"; }
    { you = "paper"; cpu = "rock"; }
    { you = "scissors"; cpu = "rock"; }
  ];
in rec {
  name = "rock-paper-scissors";
  summary = "Best-of-seven rock, paper, scissors against a scripted opponent.";

  play = picks:
    let
      step = st: r:
        let
          result = if beats r.you r.cpu then "win" else if beats r.cpu r.you then "loss" else "draw";
          you = st.you + (if result == "win" then 1 else 0);
          cpu = st.cpu + (if result == "loss" then 1 else 0);
        in {
          inherit you cpu;
          frames = st.frames
            ++ [ "you: ${r.you}  cpu: ${r.cpu}  -> ${result}   (${toString you}-${toString cpu})" ];
        };
      final = lib.foldUntil (st: st.you == 3 || st.cpu == 3) step
        { you = 0; cpu = 0; frames = [ ]; } picks;
      winner = if final.you > final.cpu then "you" else if final.cpu > final.you then "cpu" else "tie";
    in { inherit (final) you cpu frames; inherit winner; };

  demo =
    let r = play rounds;
    in [ "== rock-paper-scissors ==" ] ++ r.frames
      ++ [ "Final: you ${toString r.you} - ${toString r.cpu} cpu — ${r.winner} wins" ];
}
