# 15 — Towers of Hanoi
let
  inherit (builtins) head tail foldl';
  lib = import ../lib.nix;

  hanoi = n: from: to: via:
    if n == 0 then [ ]
    else hanoi (n - 1) from via to
      ++ [ [ from to ] ]
      ++ hanoi (n - 1) via to from;

  render = pegs:
    lib.join "\n" [
      "A: ${lib.join " " (map toString pegs.A)}"
      "B: ${lib.join " " (map toString pegs.B)}"
      "C: ${lib.join " " (map toString pegs.C)}"
    ];

  move = pegs: m:
    let
      from = head m;
      to = head (tail m);
      disk = head pegs.${from};
    in pegs // {
      ${from} = tail pegs.${from};
      ${to} = [ disk ] ++ pegs.${to};
    };
in rec {
  name = "towers-of-hanoi";
  summary = "Move four discs between three pegs with the classic recursive solution.";

  start = { A = [ 1 2 3 4 ]; B = [ ]; C = [ ]; };

  play = n:
    let
      moves = hanoi n "A" "C" "B";
      step = st: m:
        let pegs = move st.pegs m;
        in {
          inherit pegs;
          frames = st.frames ++ [ "${head m} -> ${head (tail m)}\n${render pegs}" ];
        };
      final = foldl' step { pegs = start; frames = [ "start\n${render start}" ]; } moves;
    in { inherit (final) pegs frames; moves = builtins.length moves; };

  demo =
    let r = play 4;
    in [ "== towers-of-hanoi ==" ] ++ r.frames ++ [ "Solved in ${toString r.moves} moves." ];
}
