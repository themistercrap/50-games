/* 15 — Fifteen Puzzle */
#include "common.h"

static int board[9] = { 1, 2, 3, 4, 5, 6, 7, 8, 0 };

static int is_solved(void) {
    for (int i = 0; i < 8; i++) if (board[i] != i + 1) return 0;
    return board[8] == 0;
}

static int adjacent(int a, int b) {
    int ra = a / 3, ca = a % 3, rb = b / 3, cb = b % 3;
    return (ra == rb && (ca - cb == 1 || cb - ca == 1))
        || (ca == cb && (ra - rb == 1 || rb - ra == 1));
}

static int slide(int tile) {
    int from = -1, blank = -1;
    for (int i = 0; i < 9; i++) {
        if (board[i] == tile) from = i;
        if (board[i] == 0) blank = i;
    }
    if (from < 0 || !adjacent(from, blank)) return 0;
    board[blank] = tile;
    board[from] = 0;
    return 1;
}

static void render(void) {
    for (int y = 0; y < 3; y++) {
        for (int x = 0; x < 3; x++) {
            int v = board[y * 3 + x];
            if (v) printf("%d ", v);
            else printf("  ");
        }
        puts("");
    }
    puts("");
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int script[] = { 8, 7, 4, 5, 5, 4, 7, 8 };
    puts("== fifteen-puzzle ==");
    render();
    if (demo) {
        for (int i = 0; i < (int)(sizeof script / sizeof script[0]); i++) {
            printf("slide %d\n", script[i]);
            slide(script[i]);
            render();
        }
    } else {
        while (!is_solved()) {
            int tile = prompt_int("slide tile (1-8):", 1, 8);
            if (!slide(tile)) puts("That tile cannot move.");
            render();
        }
    }
    puts(is_solved() ? "Solved!" : "Still scrambled.");
    return 0;
}
