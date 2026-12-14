/* 03 — Tic-Tac-Toe */
#include "common.h"

static const int LINES[8][3] = {
    { 0, 1, 2 }, { 3, 4, 5 }, { 6, 7, 8 },
    { 0, 3, 6 }, { 1, 4, 7 }, { 2, 5, 8 },
    { 0, 4, 8 }, { 2, 4, 6 }
};

static char winner(const char b[9]) {
    for (int i = 0; i < 8; i++) {
        char c = b[LINES[i][0]];
        if (c != ' ' && c == b[LINES[i][1]] && c == b[LINES[i][2]]) return c;
    }
    for (int i = 0; i < 9; i++) if (b[i] == ' ') return ' ';
    return 'D';
}

static void render(const char b[9]) {
    puts("");
    for (int r = 0; r < 3; r++) {
        printf(" %c | %c | %c\n", b[r * 3], b[r * 3 + 1], b[r * 3 + 2]);
        if (r < 2) puts("---+---+---");
    }
    puts("");
}

static int winning_move(const char b[9], char c) {
    for (int i = 0; i < 9; i++) {
        if (b[i] != ' ') continue;
        char copy[9];
        memcpy(copy, b, 9);
        copy[i] = c;
        if (winner(copy) == c) return i;
    }
    return -1;
}

static int ai_move(const char b[9]) {
    int m = winning_move(b, 'O');
    if (m >= 0) return m;
    m = winning_move(b, 'X');
    if (m >= 0) return m;
    if (b[4] == ' ') return 4;
    const int corners[4] = { 0, 2, 6, 8 };
    for (int i = 0; i < 4; i++) if (b[corners[i]] == ' ') return corners[i];
    for (int i = 0; i < 9; i++) if (b[i] == ' ') return i;
    return -1;
}

static void play(int demo) {
    char b[9];
    memset(b, ' ', sizeof b);
    int turn = 0;
    const int xmoves[] = { 0, 1, 2 };
    const int omoves[] = { 3, 4 };

    render(b);
    while (winner(b) == ' ') {
        int move;
        if (turn % 2 == 0) {
            if (demo) {
                move = xmoves[turn / 2];
                printf("X plays %d\n", move);
            } else {
                move = prompt_int("Your move (1-9):", 1, 9) - 1;
            }
            if (b[move] != ' ') {
                puts("That square is taken.");
                continue;
            }
            b[move] = 'X';
        } else {
            move = demo ? omoves[turn / 2] : ai_move(b);
            printf("O plays %d\n", move + 1);
            b[move] = 'O';
        }
        turn++;
        render(b);
    }
    char w = winner(b);
    if (w == 'D') puts("Result: draw");
    else printf("Result: %c wins\n", w);
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    play(demo);
    return 0;
}
