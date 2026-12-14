/* 13 — Battleship */
#include "common.h"

#define N 5

static int ship[N][N];
static int shot[N][N];
static int hits, total_ships = 6;

static void render(void) {
    printf("   ");
    for (int x = 0; x < N; x++) printf("%d ", x + 1);
    puts("");
    for (int y = 0; y < N; y++) {
        printf("%2d ", y + 1);
        for (int x = 0; x < N; x++) {
            if (shot[x][y]) printf("%c ", ship[x][y] ? 'H' : 'M');
            else printf(". ");
        }
        puts("");
    }
}

static int fire(int x, int y) {
    if (shot[x][y]) { puts("Already fired there."); return -1; }
    shot[x][y] = 1;
    if (ship[x][y]) { hits++; return 1; }
    return 0;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const int cells[][2] = { { 0, 0 }, { 0, 1 }, { 1, 1 }, { 3, 3 }, { 3, 4 }, { 4, 3 } };
    int demo_shots[][2] = { { 0, 0 }, { 2, 2 }, { 0, 1 }, { 1, 1 }, { 3, 3 }, { 3, 4 }, { 4, 3 } };
    int shots = demo ? (int)(sizeof demo_shots / sizeof demo_shots[0]) : 12;

    memset(ship, 0, sizeof ship);
    memset(shot, 0, sizeof shot);
    for (int i = 0; i < ARRAY_LEN(cells); i++) ship[cells[i][0]][cells[i][1]] = 1;

    puts("== battleship ==");
    render();
    for (int i = 0; i < shots && hits < total_ships; i++) {
        int x, y;
        if (demo) {
            x = demo_shots[i][0];
            y = demo_shots[i][1];
            printf("fire (%d,%d)\n", x + 1, y + 1);
        } else {
            x = prompt_int("column (1-5):", 1, N) - 1;
            y = prompt_int("row (1-5):", 1, N) - 1;
        }
        int r = fire(x, y);
        if (r < 0) continue;
        render();
    }
    printf("%d hit(s) — %s\n", hits, hits == total_ships ? "fleet destroyed!" : "keep firing");
    return 0;
}
