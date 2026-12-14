/* 06 — Connect Four */
#include "common.h"

#define W 7
#define H 6

static char board[H][W];

static int drop(int col, char disc) {
    for (int y = H - 1; y >= 0; y--) {
        if (board[y][col] == ' ') {
            board[y][col] = disc;
            return y;
        }
    }
    return -1;
}

static int win_at(int x, int y, char c) {
    const int dirs[4][2] = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } };
    for (int d = 0; d < 4; d++) {
        int count = 1;
        for (int s = -1; s <= 1; s += 2) {
            for (int i = 1; i < 4; i++) {
                int nx = x + dirs[d][0] * i * s;
                int ny = y + dirs[d][1] * i * s;
                if (nx < 0 || nx >= W || ny < 0 || ny >= H || board[ny][nx] != c) break;
                count++;
            }
        }
        if (count >= 4) return 1;
    }
    return 0;
}

static char winner(void) {
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++)
            if (board[y][x] != ' ' && win_at(x, y, board[y][x])) return board[y][x];
    return ' ';
}

static void render(void) {
    puts("");
    for (int y = 0; y < H; y++) {
        printf("|");
        for (int x = 0; x < W; x++) printf("%c|", board[y][x]);
        puts("");
    }
    printf(" ");
    for (int x = 0; x < W; x++) printf("%d ", x + 1);
    puts("\n");
}

static int ai_move(void) {
    char disc = 'O';
    for (int col = 0; col < W; col++) {
        int y = -1;
        for (int r = H - 1; r >= 0; r--) if (board[r][col] == ' ') { y = r; break; }
        if (y < 0) continue;
        board[y][col] = disc;
        int w = win_at(col, y, disc);
        board[y][col] = ' ';
        if (w) return col;
    }
    for (int col = 0; col < W; col++) {
        int y = -1;
        for (int r = H - 1; r >= 0; r--) if (board[r][col] == ' ') { y = r; break; }
        if (y < 0) continue;
        board[y][col] = 'X';
        int w = win_at(col, y, 'X');
        board[y][col] = ' ';
        if (w) return col;
    }
    int order[W] = { 3, 2, 4, 1, 5, 0, 6 };
    for (int i = 0; i < W; i++) if (board[0][order[i]] == ' ') return order[i];
    return -1;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const int script[] = { 0, 1, 0, 1, 0, 1, 0 };
    int moves = demo ? (int)(sizeof script / sizeof script[0]) : 0;

    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) board[y][x] = ' ';

    render();
    char turn = 'X';
    for (int i = 0; ; i++) {
        int col;
        if (demo) {
            if (i >= moves) break;
            col = script[i];
            printf("%c drops in column %d\n", turn, col + 1);
        } else {
            if (turn == 'X') col = prompt_int("Your column (1-7):", 1, W) - 1;
            else { col = ai_move(); printf("O drops in column %d\n", col + 1); }
        }
        if (drop(col, turn) < 0) { puts("Column full."); continue; }
        render();
        if (winner() != ' ') break;
        turn = turn == 'X' ? 'O' : 'X';
    }
    char w = winner();
    if (w == ' ') puts("No winner yet.");
    else printf("Winner: %c\n", w);
    return 0;
}
