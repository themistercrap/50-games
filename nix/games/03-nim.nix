# 03 — Nim
let
  inherit (builtins) elemAt foldl' filter head bitXor;
  lib = import ../lib.nix;
in rec {
  name = "nim";
  summary = "Nim with optimal play computed from the pile xor (nim-sum).";

  nimSum = piles: foldl' (a: p: bitXor a p) 0 piles;

  bestMove = piles:
    let
      s = nimSum piles;
      idx = lib.indexOf true (map (p: p > 0 && bitXor s p < p) piles);
    in
    if idx == null then null
    else {
      pile = idx;
      take = elemAt piles idx - bitXor s (elemAt piles idx);
    };

  applyMove = piles: m:
    lib.setAt piles m.pile (elemAt piles m.pile - m.take);

  render = piles: "[ ${lib.join " " (map toString piles)} ]  nim-sum=${toString (nimSum piles)}";

  play = initial:
    let
      step = st:
        if st.over then st
        else
          let
            move =
              if st.turn == "you" then bestMove st.piles
              else
                let idx = lib.indexOf true (map (p: p > 0) st.piles);
                in { pile = idx; take = 1; };
            piles = applyMove st.piles move;
            over = lib.all (p: p == 0) piles;
            winner = if over then st.turn else null;
          in {
            inherit piles over winner;
            turn = if st.turn == "you" then "computer" else "you";
            frames = st.frames
              ++ [ "${st.turn} takes ${toString move.take} from pile ${toString move.pile}: ${render piles}" ];
          };
      final = foldl' (st: _: step st) {
        piles = initial;
        turn = "you";
        over = false;
        winner = null;
        frames = [ "Start: ${render initial}" ];
      } (lib.range 1 40);
    in { inherit (final) piles winner frames; };

  demo =
    let r = play [ 3 4 5 ];
    in [ "== nim ==" ] ++ r.frames
      ++ [ (if r.winner == null then "No winner" else "${r.winner} win${if r.winner == "you" then "" else "s"}") ];
}
