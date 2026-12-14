# 50 Games

Fifty small terminal games in a single repository — **30 written in Nix**, **20 written in C**.

The Nix games are pure evaluation: each one has a `demo` transcript that plays a scripted
session and prints every step. The C games are standalone programs with an interactive mode
and a deterministic `--demo` mode so they can be tested in CI.

## Layout

```
.
├── flake.nix            # builds all C games, checks every Nix game
├── Makefile             # plain make build for the C games
├── nix/
│   ├── lib.nix          # shared list/grid helpers
│   ├── check.nix        # evaluates all 30 Nix games
│   └── games/           # 30 pure-Nix games
├── c/                   # 20 standalone C99 games + common.h
└── scripts/
    ├── nix-game.sh      # play a Nix game
    └── list.sh          # list all 50 games
```

## Nix games (30)

Run one demo:

```sh
./scripts/nix-game.sh 03-nim
```

| # | Game | # | Game | # | Game |
|---|------|---|------|---|------|
| 01 | tic-tac-toe | 11 | snake | 21 | craps |
| 02 | connect-four | 12 | minesweeper | 22 | sokoban |
| 03 | nim | 13 | sudoku | 23 | maze |
| 04 | guess-the-number | 14 | n-queens | 24 | peg-solitaire |
| 05 | hangman | 15 | towers-of-hanoi | 25 | simon |
| 06 | wordle | 16 | fifteen-puzzle | 26 | pong |
| 07 | mastermind | 17 | lights-out | 27 | tetris |
| 08 | rock-paper-scissors | 18 | battleship | 28 | flappy-bird |
| 09 | 2048 | 19 | blackjack | 29 | word-ladder |
| 10 | game-of-life | 20 | yahtzee | 30 | dice-poker |

Every game module exposes `name`, `summary`, `play` and a `demo` list of strings.
Check them all with:

```sh
nix-instantiate --eval --strict --json nix/check.nix
```

## C games (20)

Build and run the demos:

```sh
make          # uses gcc/cc
make demo     # run every game with --demo
./build/03-tic-tac-toe
```

| # | Game | # | Game | # | Game | # | Game |
|---|------|---|------|---|------|---|------|
| 01 | guess | 06 | connect4 | 11 | wordle | 16 | lightsout |
| 02 | hangman | 07 | snake | 12 | rock-paper-scissors | 17 | life |
| 03 | tic-tac-toe | 08 | blackjack | 13 | battleship | 18 | tetris |
| 04 | 2048 | 09 | nim | 14 | sokoban | 19 | sudoku |
| 05 | minesweeper | 10 | mastermind | 15 | fifteen | 20 | maze |

Each C game supports `--demo` (deterministic transcript) and an interactive mode.

## Nix flake

```sh
nix build .#c-games        # all 20 binaries in ./result/bin
nix run .#c-nim            # build and run one C game
nix flake check            # build C games + evaluate every Nix game demo
```

The C games use only the C standard library; there is no ncurses dependency.

## License

MIT
