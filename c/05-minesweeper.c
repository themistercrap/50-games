/* 05 — Minesweeper */
#include "common.h"

#define W 6
#define H 6

static int mine[W][H];
static int open_cell[W][H];
static int safe_left;

static int neighbours(int x, int y) {
    int n = 0;
    for (int dy = -1; dy <= 1; dy++)
        for (int dx = -1; dx <= 1; dx++) {
            if (!dx && !dy) continue;
            int nx = x + dx, ny = y + dy;
            if (nx >= 0 && nx < W && ny >= 0 && ny < H && mine[nx][ny]) n++;
        }
    return n;
}

static void render(int show_mines) {
    printf("   ");
    for (int x = 0; x < W; x++) printf("%d ", x + 1);
    puts("");
    for (int y = 0; y < H; y++) {
        printf("%2d ", y + 1);
        for (int x = 0; x < W; x++) {
            if (open_cell[x][y]) {
                int n = neighbours(x, y);
                printf("%c ", n ? '0' + n : '.');
            } else if (show_mines && mine[x][y]) {
                printf("* ");
            } else {
                printf("# ");
            }
        }
        puts("");
    }
}

static void reveal(int x, int y) {
    if (x < 0 || x >= W || y < 0 || y >= H) return;
    if (open_cell[x][y]) return;
    open_cell[x][y] = 1;
    safe_left--;
    if (neighbours(x, y) == 0) {
        for (int dy = -1; dy <= 1; dy++)
            for (int dx = -1; dx <= 1; dx++)
                if (dx || dy) reveal(x + dx, y + dy);
    }
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const int initial[][2] = { { 0, 0 }, { 3, 1 }, { 1, 3 }, { 4, 4 }, { 5, 2 } };
    int shots[][2] = { { 2, 2 }, { 5, 5 }, { 0, 5 }, { 3, 3 } };
    int demo_shots = demo ? 4 : 0;

    memset(mine, 0, sizeof mine);
    memset(open_cell, 0, sizeof open_cell);
    if (demo) {
        for (int i = 0; i < ARRAY_LEN(initial); i++) mine[initial[i][0]][initial[i][1]] = 1;
    } else {
        srand((unsigned)time(NULL));
        for (int placed = 0; placed < 5;) {
            int x = rand() % W, y = rand() % H;
            if (!mine[x][y]) { mine[x][y] = 1; placed++; }
        }
    }
    safe_left = W * H;
    for (int x = 0; x < W; x++)
        for (int y = 0; y < H; y++)
            if (mine[x][y]) safe_left--;

    puts("== minesweeper ==");
    render(0);

    for (int turn = 0; safe_left > 0; turn++) {
        int x, y;
        if (demo) {
            if (turn >= demo_shots) {
                puts("Demo shots done.");
                break;
            }
            x = shots[turn][0];
            y = shots[turn][1];
            printf("reveal (%d,%d)\n", x + 1, y + 1);
        } else {
            x = prompt_int("column (1-6):", 1, W) - 1;
            y = prompt_int("row (1-6):", 1, H) - 1;
            if (open_cell[x][y]) { puts("Already open."); continue; }
        }
        if (mine[x][y]) {
            puts("BOOM! You hit a mine.");
            render(1);
            return 0;
        }
        reveal(x, y);
        render(0);
    }
    if (safe_left <= 0) puts("You cleared the minefield!");
    return 0;
}
