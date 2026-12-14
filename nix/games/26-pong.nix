# 26 — Pong
let
  inherit (builtins) elemAt foldl';
  lib = import ../lib.nix;
  w = 20;
  h = 10;
  steps = 24;

  moveToward = target: current: if target > current then current + 1 else if target < current then current - 1 else current;
in rec {
  name = "pong";
  summary = "Simulate a short rally with wall bounces and simple paddle tracking.";

  play = n:
    let
      step = st: t:
        let
          ball = st.ball;
          vx = st.vx;
          vy = st.vy;
          bx = elemAt ball 0 + vx;
          by0 = elemAt ball 1 + vy;
          by = if by0 <= 0 then 1 else if by0 >= h - 1 then h - 2 else by0;
          nvy = if by0 <= 0 || by0 >= h - 1 then -vy else vy;
          left = moveToward by st.left;
          right = if t - (t / 2) * 2 == 0 then moveToward by st.right else st.right;
          leftHit = bx <= 1 && by >= left - 1 && by <= left + 1;
          rightHit = bx >= w - 2 && by >= right - 1 && by <= right + 1;
          leftScore = bx >= w - 1 && !rightHit;
          rightScore = bx <= 0 && !leftHit;
        in {
          ball = [ bx by ];
          vx = if leftHit || rightHit then -vx else vx;
          vy = nvy;
          inherit left right;
          score = [
            (elemAt st.score 0 + (if leftScore then 1 else 0))
            (elemAt st.score 1 + (if rightScore then 1 else 0))
          ];
          frames = st.frames
            ++ [ "ball (${toString bx},${toString by})  paddles ${toString left}/${toString right}  score ${toString (elemAt st.score 0)}-${toString (elemAt st.score 1)}" ];
        };
      final = foldl' step
        { ball = [ 10 5 ]; vx = 1; vy = 2; left = 5; right = 5; score = [ 0 0 ]; frames = [ ]; }
        (lib.range 1 n);
    in {
      inherit (final) score frames;
      winner = if elemAt final.score 0 > elemAt final.score 1 then "left"
        else if elemAt final.score 1 > elemAt final.score 0 then "right" else "tie";
    };

  demo =
    let r = play steps;
    in [ "== pong ==" ] ++ r.frames
      ++ [ "Final score ${toString (elemAt r.score 0)}-${toString (elemAt r.score 1)} — ${r.winner}" ];
}
