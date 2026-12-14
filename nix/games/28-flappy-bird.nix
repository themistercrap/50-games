# 28 — Flappy Bird
let
  inherit (builtins) elemAt foldl' length;
  lib = import ../lib.nix;
  h = 12;
  ground = h - 1;
  pipes = [ { x = 10; gap = 5; } { x = 16; gap = 4; } { x = 22; gap = 6; } ];
  flapFrames = [ 3 6 10 14 ];

  pipeAt = x: lib.any (p: p.x == x) pipes;
  gapAt = x: let p = builtins.head (builtins.filter (q: q.x == x) pipes); in p.gap;

  render = bird: x:
    lib.join "\n" (builtins.genList (y:
      if y == bird then
        lib.join "" (builtins.genList (c: if c == 0 then ">" else if pipeAt c && (y < gapAt c || y > gapAt c + 1) then "|" else " ") 24)
      else
        lib.join "" (builtins.genList (c: if pipeAt c && (y < gapAt c || y > gapAt c + 1) then "|" else " ") 24)
    ) h);
in rec {
  name = "flappy-bird";
  summary = "Flap through three pipes with gravity and a fixed flap schedule.";

  play = frames:
    let
      step = st: t:
        let
          flap = lib.elem t flapFrames;
          vy = if flap then -2 else st.vy + 1;
          y = st.y + vy;
          crashed = y <= 0 || y >= ground;
          passed = lib.count (p: p.x <= st.x) pipes;
        in {
          y = if crashed then st.y else y;
          vy = if crashed then 0 else vy;
          x = st.x + 1;
          over = st.over || crashed;
          score = if lib.elem st.x (builtins.map (p: p.x) pipes) then st.score + 1 else st.score;
          frames = st.frames ++ [ "t=${toString t} bird y=${toString (if crashed then st.y else y)}${if flap then " (flap)" else ""}${if crashed then " CRASH" else ""}" ];
        };
      final = lib.foldUntil (st: st.over) (st: t: step st t)
        { y = 6; vy = 0; x = 0; over = false; score = 0; frames = [ "start" ]; }
        (lib.range 1 (length frames));
    in final;

  demo =
    let r = play (lib.range 1 30);
    in [ "== flappy-bird ==" ] ++ r.frames
      ++ [ (if r.over then "Crashed after score ${toString r.score}." else "Still flying! Score ${toString r.score}") ];
}
