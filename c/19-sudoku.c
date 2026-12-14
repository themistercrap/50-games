/* 19 — Sudoku (4x4) */
#include "common.h"

#define N 4

static int puzzle[N][N] = {
    { 1, 0, 0, 4 },
    { 0, 4, 1, 0 },
    { 0, 1, 4, 0 },
    { 4, 0, 0, 1 }
};

static int valid(int b[N][N], int r, int c, int v) {
    for (int i = 0; i < N; i++) {
        if (b[r][i] == v || b[i][c] == v) return 0;
    }
    int br = (r / 2) * 2, bc = (c / 2) * 2;
    for (int y = 0; y < 2; y++)
        for (int x = 0; x < 2; x++)
            if (b[br + y][bc + x] == v) return 0;
    return 1;
}

static int solve(int b[N][N]) {
    for (int r = 0; r < N; r++)
        for (int c = 0; c < N; c++) {
            if (b[r][c]) continue;
            for (int v = 1; v <= N; v++) {
                if (!valid(b, r, c, v)) continue;
                b[r][c] = v;
                if (solve(b)) return 1;
                b[r][c] = 0;
            }
            return 0;
        }
    return 1;
}

static void render(int b[N][N]) {
    for (int r = 0; r < N; r++) {
        for (int c = 0; c < N; c++) printf("%d ", b[r][c]);
        putchar('\n');
    }
    putchar('\n');
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int board[N][N];
    memcpy(board, puzzle, sizeof board);
    int given[N][N];
    memcpy(given, puzzle, sizeof board);

    puts("== sudoku ==");
    render(board);

    if (demo) {
        int solution[N][N];
        memcpy(solution, puzzle, sizeof board);
        solve(solution);
        puts("Solution:");
        render(solution);
        return 0;
    }

    for (;;) {
        int r = prompt_int("row (0 to quit):", 0, N);
        if (r == 0) break;
        int c = prompt_int("column (1-4):", 1, N) - 1;
        int v = prompt_int("value (1-4):", 1, N);
        r--;
        if (given[r][c]) { puts("That cell is fixed."); continue; }
        if (!valid(board, r, c, v)) { puts("Conflicts with the board."); continue; }
        board[r][c] = v;
        render(board);
        int done = 1;
        for (int y = 0; y < N; y++)
            for (int x = 0; x < N; x++) if (!board[y][x]) done = 0;
        if (done) { puts("Solved!"); break; }
    }
    return 0;
}
