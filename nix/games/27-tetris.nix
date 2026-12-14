# 27 — Tetris (piece placement)
let
  inherit (builtins) elemAt foldl' length;
  lib = import ../lib.nix;
  w = 8;
  h = 12;

  blankRow = lib.replicate w ".";
  blank = lib.replicate h blankRow;

  shapes = {
    I = [ [ 0 0 ] [ 0 1 ] [ 0 2 ] [ 0 3 ] ];
    O = [ [ 0 0 ] [ 1 0 ] [ 0 1 ] [ 1 1 ] ];
    T = [ [ 0 0 ] [ 1 0 ] [ 2 0 ] [ 1 1 ] ];
    L = [ [ 0 0 ] [ 0 1 ] [ 0 2 ] [ 1 2 ] ];
    S = [ [ 1 0 ] [ 2 0 ] [ 0 1 ] [ 1 1 ] ];
  };

  cells = shape: col: builtins.map (c: [ (elemAt c 0 + col) (elemAt c 1) ]) shapes.${shape};

  fits = b: cs: lib.all (p:
    let x = elemAt p 0; y = elemAt p 1;
    in x >= 0 && x < w && y >= 0 && y < h && elemAt (elemAt b y) x == ".") cs;

  place = b: shape: col:
    let
      base = cells shape col;
      drop = off:
        let shifted = builtins.map (p: [ (elemAt p 0) (elemAt p 1 + off) ]) base;
        in if fits b shifted then drop (off + 1) else off - 1;
      off = drop 0;
      shifted = builtins.map (p: [ (elemAt p 0) (elemAt p 1 + off) ]) base;
      put = b: p: lib.setAt b (elemAt p 1) (lib.setAt (elemAt b (elemAt p 1)) (elemAt p 0) "#");
    in if off < 0 then b else foldl' put b shifted;

  clear = b:
    let
      kept = builtins.filter (r: lib.any (c: c == ".") r) b;
      cleared = length b - length kept;
    in lib.replicate cleared blankRow ++ kept;

  render = b: lib.join "\n" (builtins.map (r: lib.join "" r) b);
in rec {
  name = "tetris";
  summary = "Drop five tetrominoes into a 8x12 well and clear completed lines.";

  play = pieces:
    let
      step = st: p:
        let
          b = clear (place st.board p.shape p.col);
          lines = st.lines + (if clear (place st.board p.shape p.col) != place st.board p.shape p.col then 0 else 0);
        in {
          board = b;
          frames = st.frames ++ [ "${p.shape} in column ${toString p.col}\n${render b}" ];
        };
      final = foldl' step
        { board = blank; frames = [ "empty well\n${render blank}" ]; lines = 0; }
        pieces;
    in final;

  demo =
    let r = play [
      { shape = "I"; col = 0; }
      { shape = "O"; col = 2; }
      { shape = "T"; col = 4; }
      { shape = "L"; col = 6; }
      { shape = "S"; col = 3; }
    ];
    in [ "== tetris ==" ] ++ r.frames;
}
