# 11 — Snake
let
  inherit (builtins) elemAt foldl' length;
  lib = import ../lib.nix;
  w = 6;
  h = 6;
  foods = [ [ 1 2 ] [ 4 4 ] ];
  deltas = {
    "u" = [ 0 (-1) ];
    "d" = [ 0 1 ];
    "l" = [ (-1) 0 ];
    "r" = [ 1 0 ];
  };

  same = a: b: elemAt a 0 == elemAt b 0 && elemAt a 1 == elemAt b 1;

  at = body: p: lib.any (q: same p q) body;

  render = body: food: score:
    let
      rows = lib.grid w h (x: y:
        if same [ x y ] (lib.last body) then "O"
        else if at body [ x y ] then "o"
        else if same [ x y ] food then "*"
        else ".");
    in "score=${toString score}\n" + lib.join "\n" (map (r: lib.join " " r) rows);
in rec {
  name = "snake";
  summary = "Steer a growing snake around a 6x6 grid toward two pieces of food.";

  start = [ [ 1 1 ] [ 0 1 ] ];
  startFood = lib.head foods;

  play = moves:
    let
      step = st: dir:
        if st.over then st
        else
          let
            d = deltas.${dir} or [ 0 0 ];
            head = lib.head st.body;
            newHead = [ (elemAt head 0 + elemAt d 0) (elemAt head 1 + elemAt d 1) ];
            hitWall = elemAt newHead 0 < 0 || elemAt newHead 0 >= w || elemAt newHead 1 < 0 || elemAt newHead 1 >= h;
            eat = same newHead st.food;
            hitSelf = at st.body newHead && !(same newHead (lib.last st.body) && !eat);
            over = hitWall || hitSelf;
            body = if over then st.body else [ newHead ] ++ (if eat then st.body else lib.init st.body);
            score = st.score + (if eat then 1 else 0);
            remaining = if eat then builtins.filter (f: !(same f st.food)) st.remaining else st.remaining;
            nextFood = if remaining == [ ] then st.food else lib.head remaining;
          in {
            inherit body over score remaining;
            food = nextFood;
            frames = st.frames
              ++ [ "move '${dir}'${if over then " (crash)" else if eat then " (yum)" else ""}\n${render body nextFood score}" ];
          };
      final = lib.foldUntil (st: st.over || st.score == length foods) step
        { body = start; food = startFood; score = 0; over = false; remaining = foods; frames = [ (render start startFood 0) ]; }
        moves;
    in final;

  demo =
    let r = play (lib.chars "dddrrr");
    in [ "== snake ==" ] ++ r.frames
      ++ [ (if r.over then "Snake crashed." else "Snake ate all ${toString r.score} food(s)!") ];
}
