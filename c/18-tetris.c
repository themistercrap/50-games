/* 18 — Tetris (piece placement) */
#include "common.h"

#define W 8
#define H 12

typedef struct {
    const char *name;
    int cells[4][2];
} Piece;

static const Piece PIECES[] = {
    { "I", { { 0, 0 }, { 1, 0 }, { 2, 0 }, { 3, 0 } } },
    { "O", { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } },
    { "T", { { 0, 0 }, { 1, 0 }, { 2, 0 }, { 1, 1 } } },
    { "L", { { 0, 0 }, { 0, 1 }, { 0, 2 }, { 1, 2 } } },
    { "S", { { 1, 0 }, { 2, 0 }, { 0, 1 }, { 1, 1 } } }
};

static char board[H][W];

static int fits(int shape, int col, int off) {
    for (int i = 0; i < 4; i++) {
        int x = PIECES[shape].cells[i][0] + col;
        int y = PIECES[shape].cells[i][1] + off;
        if (x < 0 || x >= W || y >= H) return 0;
        if (y >= 0 && board[y][x] != '.') return 0;
    }
    return 1;
}

static int place(int shape, int col) {
    if (!fits(shape, col, 0)) return 0;
    int off = 0;
    while (fits(shape, col, off + 1)) off++;
    for (int i = 0; i < 4; i++) {
        int x = PIECES[shape].cells[i][0] + col;
        int y = PIECES[shape].cells[i][1] + off;
        board[y][x] = '#';
    }
    return 1;
}

static int clear_lines(void) {
    int cleared = 0;
    for (int y = H - 1; y >= 0; y--) {
        int full = 1;
        for (int x = 0; x < W; x++) if (board[y][x] == '.') full = 0;
        if (full) {
            cleared++;
            for (int yy = y; yy > 0; yy--) memcpy(board[yy], board[yy - 1], W);
            memset(board[0], '.', W);
            y++;
        }
    }
    return cleared;
}

static void render(void) {
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) putchar(board[y][x]);
        putchar('\n');
    }
    puts("");
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const int demo_shapes[] = { 0, 1, 2, 3, 4 };
    const int demo_cols[] = { 0, 2, 4, 6, 3 };
    const int demo_n = 5;
    int lines = 0;

    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) board[y][x] = '.';

    puts("== tetris ==");
    render();

    for (int i = 0; i < (demo ? demo_n : 8); i++) {
        int shape = i % ARRAY_LEN(PIECES);
        int col;
        if (demo) {
            shape = demo_shapes[i];
            col = demo_cols[i];
            printf("%s in column %d\n", PIECES[shape].name, col + 1);
        } else {
            printf("piece %s\n", PIECES[shape].name);
            col = prompt_int("column (1-8):", 1, W) - 1;
        }
        if (!place(shape, col)) { puts("Does not fit — skipped."); continue; }
        lines += clear_lines();
        render();
    }
    printf("Lines cleared: %d\n", lines);
    return 0;
}
