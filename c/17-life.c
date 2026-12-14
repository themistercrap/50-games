/* 17 — Game of Life */
#include "common.h"

#define W 8
#define H 6

static int cell(int b[H][W], int x, int y) {
    if (x < 0 || x >= W || y < 0 || y >= H) return 0;
    return b[y][x];
}

static int neighbours(int b[H][W], int x, int y) {
    int n = 0;
    for (int dy = -1; dy <= 1; dy++)
        for (int dx = -1; dx <= 1; dx++) {
            if (!dx && !dy) continue;
            n += cell(b, x + dx, y + dy);
        }
    return n;
}

static void step(int b[H][W]) {
    int next[H][W];
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            int n = neighbours(b, x, y);
            next[y][x] = b[y][x] ? (n == 2 || n == 3) : (n == 3);
        }
    memcpy(b, next, sizeof next);
}

static void render(int b[H][W], int gen) {
    printf("generation %d\n", gen);
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) putchar(b[y][x] ? '#' : '.');
        putchar('\n');
    }
    putchar('\n');
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int board[H][W] = {
        { 0, 0, 0, 0, 0, 0, 0, 0 },
        { 0, 0, 1, 0, 0, 0, 0, 0 },
        { 0, 0, 0, 1, 0, 0, 0, 0 },
        { 0, 1, 1, 1, 0, 0, 0, 0 },
        { 0, 0, 0, 0, 0, 0, 0, 0 },
        { 0, 0, 0, 0, 0, 0, 0, 0 }
    };

    puts("== game-of-life ==");
    render(board, 0);
    if (demo) {
        for (int g = 1; g <= 4; g++) {
            step(board);
            render(board, g);
        }
        return 0;
    } else {
        for (;;) {
            char buf[16];
            printf("Enter=step, q=quit: ");
            fflush(stdout);
            read_line(buf, sizeof buf);
            if (buf[0] == 'q') break;
            step(board);
            render(board, -1);
        }
    }
    return 0;
}
