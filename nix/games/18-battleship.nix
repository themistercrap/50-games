# 18 — Battleship
let
  inherit (builtins) elemAt;
  lib = import ../lib.nix;
  n = 5;
  ships = [ [ 0 0 ] [ 0 1 ] [ 1 1 ] [ 3 3 ] [ 3 4 ] [ 4 3 ] ];
  isShip = x: y: lib.any (s: elemAt s 0 == x && elemAt s 1 == y) ships;

  render = shots:
    let
      shown = lib.grid n n (x: y:
        if lib.any (s: elemAt s 0 == x && elemAt s 1 == y) shots
        then (if isShip x y then "H" else "M")
        else ".");
    in lib.join "\n" (map (r: lib.join " " r) shown);
in rec {
  name = "battleship";
  summary = "Fire at a 5x5 grid hiding six ship squares and count hits.";

  play = shots:
    let
      step = st: s:
        let hit = isShip (elemAt s 0) (elemAt s 1);
        in {
          shots = st.shots ++ [ s ];
          hits = st.hits + (if hit then 1 else 0);
          frames = st.frames
            ++ [ "fire (${toString (elemAt s 0)},${toString (elemAt s 1)}) -> ${if hit then "HIT" else "miss"}\n${render (st.shots ++ [ s ])}" ];
        };
      final = lib.foldUntil (st: st.hits == 6) step
        { shots = [ ]; hits = 0; frames = [ "Let the battle begin" ]; } shots;
    in final;

  demo =
    let r = play [ [ 0 0 ] [ 2 2 ] [ 0 1 ] [ 1 1 ] [ 3 3 ] [ 3 4 ] [ 4 3 ] ];
    in [ "== battleship ==" ] ++ r.frames
      ++ [ "${toString r.hits} hit(s) — ${if r.hits == 6 then "fleet destroyed!" else "keep firing"}" ];
}
