/* 14 — Sokoban */
#include "common.h"

#define W 9
#define H 6

static const char *MAP[H] = {
    "#########",
    "#       #",
    "# @ $ . #",
    "#   $ . #",
    "#       #",
    "#########"
};

static int wall[W][H];
static int goal[W][H];
static int box[W][H];
static int px, py;

static void reset(void) {
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            char c = MAP[y][x];
            wall[x][y] = c == '#';
            goal[x][y] = c == '.';
            box[x][y] = c == '$';
            if (c == '@') { px = x; py = y; }
        }
    }
}

static void render(void) {
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            if (wall[x][y]) putchar('#');
            else if (x == px && y == py) putchar('@');
            else if (box[x][y]) putchar(goal[x][y] ? '*' : '$');
            else if (goal[x][y]) putchar('.');
            else putchar(' ');
        }
        putchar('\n');
    }
    putchar('\n');
}

static int solved(void) {
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++)
            if (goal[x][y] && !box[x][y]) return 0;
    return 1;
}

static int move(char dir) {
    int dx = 0, dy = 0;
    if (dir == 'w') dy = -1;
    else if (dir == 's') dy = 1;
    else if (dir == 'a') dx = -1;
    else if (dir == 'd') dx = 1;
    else return 1;

    int nx = px + dx, ny = py + dy;
    if (wall[nx][ny]) return 1;

    if (box[nx][ny]) {
        int bx = nx + dx, by = ny + dy;
        if (wall[bx][by] || box[bx][by]) return 1;
        box[nx][ny] = 0;
        box[bx][by] = 1;
    }
    px = nx;
    py = ny;
    return solved() ? 2 : 1;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const char *script = "dddwaaaassdddd";
    reset();
    puts("== sokoban ==");
    render();

    if (demo) {
        for (const char *p = script; *p; p++) {
            printf("move %c\n", *p);
            int r = move(*p);
            render();
            if (r == 2) { puts("All crates on goals. Solved!"); return 0; }
        }
        puts("Demo ended without a win.");
    } else {
        for (;;) {
            char d = prompt_char("Move (w/a/s/d, q to quit):", "wasdq");
            if (d == 'q') break;
            int r = move(d);
            render();
            if (r == 2) { puts("All crates on goals. Solved!"); return 0; }
        }
    }
    return 0;
}
