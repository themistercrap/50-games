/* 20 — Maze */
#include "common.h"

#define W 7
#define H 7

static const char *MAP[H] = {
    "#######",
    "#S....#",
    "#.###.#",
    "#...#.#",
    "###.#.#",
    "#...#E#",
    "#######"
};

typedef struct { int x, y; } Point;

static Point start, end;

static int open_cell(int x, int y) {
    return x >= 0 && x < W && y >= 0 && y < H && MAP[y][x] != '#';
}

static void render(Point p, const Point *path, int path_n) {
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            int on_path = 0;
            for (int i = 0; i < path_n; i++)
                if (path[i].x == x && path[i].y == y) on_path = 1;
            if (p.x == x && p.y == y) putchar('@');
            else if (on_path) putchar('*');
            else putchar(MAP[y][x]);
        }
        putchar('\n');
    }
    putchar('\n');
}

static int bfs(Point from, Point to, Point *path, int *path_n) {
    Point queue[W * H];
    Point parent[W][H];
    int seen[W][H];
    int head = 0, tail = 0;

    memset(seen, 0, sizeof seen);
    queue[tail++] = from;
    seen[from.y][from.x] = 1;

    while (head < tail) {
        Point p = queue[head++];
        if (p.x == to.x && p.y == to.y) {
            Point rev[W * H];
            int n = 0;
            Point cur = to;
            while (!(cur.x == from.x && cur.y == from.y)) {
                rev[n++] = cur;
                cur = parent[cur.y][cur.x];
            }
            rev[n++] = from;
            for (int i = 0; i < n; i++) path[i] = rev[n - 1 - i];
            *path_n = n;
            return 1;
        }
        const int dx[4] = { 1, -1, 0, 0 };
        const int dy[4] = { 0, 0, 1, -1 };
        for (int d = 0; d < 4; d++) {
            int nx = p.x + dx[d], ny = p.y + dy[d];
            if (!open_cell(nx, ny) || seen[ny][nx]) continue;
            seen[ny][nx] = 1;
            parent[ny][nx] = p;
            queue[tail++] = (Point){ nx, ny };
        }
    }
    return 0;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            if (MAP[y][x] == 'S') start = (Point){ x, y };
            if (MAP[y][x] == 'E') end = (Point){ x, y };
        }

    puts("== maze ==");
    Point here = start;
    render(here, NULL, 0);

    if (demo) {
        Point path[W * H];
        int n = 0;
        if (!bfs(start, end, path, &n)) { puts("No path."); return 0; }
        printf("Shortest path: %d cells\n", n);
        render(start, path, n);
        return 0;
    }

    while (!(here.x == end.x && here.y == end.y)) {
        char d = prompt_char("Move (w/a/s/d, q to quit):", "wasdq");
        if (d == 'q') break;
        int nx = here.x, ny = here.y;
        if (d == 'w') ny--;
        else if (d == 's') ny++;
        else if (d == 'a') nx--;
        else if (d == 'd') nx++;
        if (!open_cell(nx, ny)) { puts("Wall."); continue; }
        here = (Point){ nx, ny };
        render(here, NULL, 0);
    }
    puts(here.x == end.x && here.y == end.y ? "You escaped the maze!" : "Better luck next time.");
    return 0;
}
