# 22 — Sokoban
let
  inherit (builtins) elemAt foldl' head;
  lib = import ../lib.nix;

  level = [
    "#########"
    "#       #"
    "# @ $ . #"
    "#   $ . #"
    "#       #"
    "#########"
  ];

  rows = builtins.length level;
  cols = builtins.stringLength (head level);

  atChar = x: y: builtins.substring x 1 (elemAt level y);

  walls = (lib.flatten (lib.flatten (lib.grid cols rows (x: y: if atChar x y == "#" then [ [ x y ] ] else [ ]))));
  goals = (lib.flatten (lib.flatten (lib.grid cols rows (x: y: if atChar x y == "." then [ [ x y ] ] else [ ]))));
  boxes0 = (lib.flatten (lib.flatten (lib.grid cols rows (x: y: if atChar x y == "$" then [ [ x y ] ] else [ ]))));
  player0 = head ((lib.flatten (lib.flatten (lib.grid cols rows (x: y: if atChar x y == "@" then [ [ x y ] ] else [ ])))));

  same = a: b: elemAt a 0 == elemAt b 0 && elemAt a 1 == elemAt b 1;
  has = p: xs: lib.any (q: same p q) xs;

  deltas = { u = [ 0 (-1) ]; d = [ 0 1 ]; l = [ (-1) 0 ]; r = [ 1 0 ]; };
  add = a: b: [ (elemAt a 0 + elemAt b 0) (elemAt a 1 + elemAt b 1) ];

  render = st:
    lib.join "\n" (builtins.map (r: lib.join "" r) (lib.grid cols rows (x: y:
      let p = [ x y ];
      in if has p walls then "#"
         else if has p st.boxes then "$"
         else if same p st.player then "@"
         else if has p goals then "."
         else " ")));

  won = st: lib.all (g: has g st.boxes) goals;
in rec {
  name = "sokoban";
  summary = "Push two crates onto their goals in a tiny warehouse.";

  play = moves:
    let
      step = st: dir:
        if st.over then st
        else
          let
            d = deltas.${dir} or [ 0 0 ];
            target = add st.player d;
            boxAt = lib.any (b: same b target) st.boxes;
            beyond = add target d;
            blocked = has target walls || (boxAt && (has beyond walls || has beyond st.boxes));
            boxes = if boxAt && !blocked
              then builtins.map (b: if same b target then beyond else b) st.boxes
              else st.boxes;
            player = if blocked then st.player else target;
            over = lib.all (g: lib.any (b: same b g) boxes) goals;
          in {
            inherit boxes player over;
            frames = st.frames
              ++ [ "move '${dir}'${if blocked then " (blocked)" else ""}\n${render { inherit boxes player; }}" ];
          };
      final = lib.foldUntil (st: st.over) step
        { boxes = boxes0; player = player0; over = false; frames = [ "start\n${render { boxes = boxes0; player = player0; }}" ]; }
        moves;
    in final;

  demo =
    let r = play (lib.chars "rrrullllddrrrr");
    in [ "== sokoban ==" ] ++ r.frames
      ++ [ (if won r then "All crates on goals. Solved!" else "Crates remaining: ${toString (builtins.length (builtins.filter (b: !(has b goals)) r.boxes))}") ];
}
