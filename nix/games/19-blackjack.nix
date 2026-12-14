# 19 — Blackjack
let
  inherit (builtins) elemAt foldl' head tail;
  lib = import ../lib.nix;
  deck = [ 11 6 10 5 7 3 9 2 ];

  value = cards:
    let
      total = lib.sum cards;
      aces = lib.count (c: c == 11) cards;
      reduce = t: a: if t > 21 && a > 0 then reduce (t - 10) (a - 1) else t;
    in reduce total aces;

  render = who: cards:
    "${who}: ${lib.join " " (map toString cards)}  (${toString (value cards)})";
in rec {
  name = "blackjack";
  summary = "Compare a player hand and a drawing dealer from a fixed deck.";

  play = cards:
    let
      player = [ (elemAt cards 0) (elemAt cards 1) ];
      dealer = [ (elemAt cards 2) (elemAt cards 3) ];
      rest = builtins.genList (i: elemAt cards (4 + i)) (builtins.length cards - 4);
      dealerDraw = st:
        if value st.dealer >= 17 then st
        else
          let next = head st.rest;
          in {
            dealer = st.dealer ++ [ next ];
            rest = tail st.rest;
            frames = st.frames ++ [ "dealer draws ${toString next}: ${render "dealer" (st.dealer ++ [ next ])}" ];
          };
      drawn = lib.foldUntil (st: value st.dealer >= 17) (st: _: dealerDraw st)
        { inherit dealer rest; frames = [ ]; } (lib.range 1 10);
      playerScore = value player;
      dealerScore = value drawn.dealer;
      outcome = if playerScore > 21 then "dealer wins (player bust)"
        else if dealerScore > 21 then "player wins (dealer bust)"
        else if playerScore > dealerScore then "player wins"
        else if dealerScore > playerScore then "dealer wins"
        else "push";
    in {
      inherit outcome;
      frames = [
        "Deal:"
        (render "player" player)
        (render "dealer" dealer)
      ] ++ drawn.frames ++ [ "Final: player ${toString playerScore} vs dealer ${toString dealerScore} — ${outcome}" ];
    };

  demo = [ "== blackjack ==" ] ++ (play deck).frames;
}
