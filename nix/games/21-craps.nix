# 21 — Craps
let
  inherit (builtins) head tail;
  lib = import ../lib.nix;

  firstRoll = rolls: head rolls;

  playRound = rolls:
    let
      first = firstRoll rolls;
      win = "win";
      lose = "lose";
      point = first;
      chase = st:
        if st.done then st
        else
          let r = head st.rest;
          in if r == point then { done = true; result = win; rest = tail st.rest; frames = st.frames ++ [ "roll ${toString r} — point! ${win}" ]; }
             else if r == 7 then { done = true; result = lose; rest = tail st.rest; frames = st.frames ++ [ "roll ${toString r} — seven out, ${lose}" ]; }
             else { inherit (st) done result; rest = tail st.rest; frames = st.frames ++ [ "roll ${toString r} — no decision" ]; };
      initial =
        if first == 7 || first == 11 then { done = true; result = win; frames = [ "come-out ${toString first} — natural, ${win}" ]; rest = tail rolls; }
        else if first == 2 || first == 3 || first == 12 then { done = true; result = lose; frames = [ "come-out ${toString first} — craps, ${lose}" ]; rest = tail rolls; }
        else { done = false; result = null; frames = [ "come-out ${toString first} — point is ${toString first}" ]; rest = tail rolls; };
      final = lib.foldUntil (st: st.done) (st: _: chase { inherit (st) done result rest frames; }) initial (lib.range 1 30);
    in final;
in rec {
  name = "craps";
  summary = "Play two rounds of craps with a fixed roll sequence.";

  play = rolls: playRound rolls;

  demo = [
    "== craps =="
  ] ++ (playRound [ 4 4 ]).frames ++ (playRound [ 8 3 7 ]).frames;
}
