/* 04 — 2048 */
#include "common.h"

#define N 4

static int board[N][N];

static void spawn(void) {
    for (int y = 0; y < N; y++) {
        for (int x = 0; x < N; x++) {
            if (board[y][x] == 0) {
                board[y][x] = 2;
                return;
            }
        }
    }
}

static void merge_row(int row[N]) {
    int out[N] = { 0 }, n = 0;
    for (int i = 0; i < N; i++) if (row[i]) out[n++] = row[i];
    for (int i = 0; i + 1 < n; i++) {
        if (out[i] == out[i + 1]) {
            out[i] *= 2;
            for (int j = i + 1; j + 1 < n; j++) out[j] = out[j + 1];
            out[--n] = 0;
        }
    }
    for (int i = 0; i < N; i++) row[i] = out[i];
}

static void move(char dir) {
    int tmp[N];
    if (dir == 'a' || dir == 'd') {
        for (int y = 0; y < N; y++) {
            for (int x = 0; x < N; x++) tmp[x] = board[y][x];
            if (dir == 'd') {
                for (int i = 0; i < N / 2; i++) {
                    int t = tmp[i]; tmp[i] = tmp[N - 1 - i]; tmp[N - 1 - i] = t;
                }
            }
            merge_row(tmp);
            if (dir == 'd') {
                for (int i = 0; i < N / 2; i++) {
                    int t = tmp[i]; tmp[i] = tmp[N - 1 - i]; tmp[N - 1 - i] = t;
                }
            }
            for (int x = 0; x < N; x++) board[y][x] = tmp[x];
        }
    } else if (dir == 'w' || dir == 's') {
        for (int x = 0; x < N; x++) {
            for (int y = 0; y < N; y++) tmp[y] = board[y][x];
            if (dir == 's') {
                for (int i = 0; i < N / 2; i++) {
                    int t = tmp[i]; tmp[i] = tmp[N - 1 - i]; tmp[N - 1 - i] = t;
                }
            }
            merge_row(tmp);
            if (dir == 's') {
                for (int i = 0; i < N / 2; i++) {
                    int t = tmp[i]; tmp[i] = tmp[N - 1 - i]; tmp[N - 1 - i] = t;
                }
            }
            for (int y = 0; y < N; y++) board[y][x] = tmp[y];
        }
    }
    spawn();
}

static void render(void) {
    puts("");
    for (int y = 0; y < N; y++) {
        for (int x = 0; x < N; x++) {
            if (board[y][x]) printf("%4d", board[y][x]);
            else printf("   .");
        }
        puts("");
    }
    puts("");
}

static int won(void) {
    for (int y = 0; y < N; y++)
        for (int x = 0; x < N; x++)
            if (board[y][x] >= 2048) return 1;
    return 0;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    memset(board, 0, sizeof board);
    board[0][0] = 2;
    board[0][1] = 2;
    const char *script = "aaddsswwaassdd";

    render();
    if (demo) {
        for (const char *p = script; *p; p++) {
            printf("move %c\n", *p);
            move(*p);
            render();
        }
    } else {
        while (!won()) {
            char d = prompt_char("Move (w/a/s/d, q to quit):", "wasdq");
            if (d == 'q') break;
            move(d);
            render();
        }
        if (won()) puts("You reached 2048!");
    }
    return 0;
}
