/* 16 — Lights Out */
#include "common.h"

#define N 3

static void press(int b[N][N], int x, int y) {
    for (int dy = -1; dy <= 1; dy++)
        for (int dx = -1; dx <= 1; dx++) {
            if (dx && dy) continue;
            int nx = x + dx, ny = y + dy;
            if (nx >= 0 && nx < N && ny >= 0 && ny < N) b[ny][nx] = !b[ny][nx];
        }
}

static int lit(int b[N][N]) {
    int n = 0;
    for (int y = 0; y < N; y++)
        for (int x = 0; x < N; x++) n += b[y][x];
    return n;
}

static void render(int b[N][N]) {
    for (int y = 0; y < N; y++) {
        for (int x = 0; x < N; x++) printf("%s ", b[y][x] ? "O" : ".");
        puts("");
    }
    printf("(%d lights on)\n\n", lit(b));
}

static void copy(int dst[N][N], int src[N][N]) {
    memcpy(dst, src, sizeof(int) * N * N);
}

static int solve(int start[N][N], int presses[N][N]) {
    for (int mask = 0; mask < (1 << (N * N)); mask++) {
        int b[N][N];
        copy(b, start);
        memset(presses, 0, sizeof(int) * N * N);
        for (int i = 0; i < N * N; i++) {
            if (mask & (1 << i)) {
                int x = i % N, y = i / N;
                press(b, x, y);
                presses[y][x] = 1;
            }
        }
        if (lit(b) == 0) return 1;
    }
    return 0;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int start[N][N] = { { 1, 1, 0 }, { 1, 0, 1 }, { 0, 1, 1 } };
    int board[N][N];
    copy(board, start);

    puts("== lights-out ==");
    render(board);

    if (demo) {
        int presses[N][N];
        if (!solve(start, presses)) { puts("No solution."); return 0; }
        puts("Solution:");
        for (int y = 0; y < N; y++)
            for (int x = 0; x < N; x++)
                if (presses[y][x]) printf("press (%d,%d)\n", x + 1, y + 1);
        for (int y = 0; y < N; y++)
            for (int x = 0; x < N; x++)
                if (presses[y][x]) press(board, x, y);
        render(board);
        puts("All lights out!");
        return 0;
    }

    while (lit(board) > 0) {
        int x = prompt_int("column (1-3):", 1, N) - 1;
        int y = prompt_int("row (1-3):", 1, N) - 1;
        press(board, x, y);
        render(board);
    }
    puts("All lights out!");
    return 0;
}
