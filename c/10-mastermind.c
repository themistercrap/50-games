/* 10 — Mastermind */
#include "common.h"

static void score(const int *secret, const int *guess, int n, int *black, int *white) {
    *black = 0;
    *white = 0;
    int used_s[7] = { 0 }, used_g[7] = { 0 };
    for (int i = 0; i < n; i++) {
        if (secret[i] == guess[i]) { (*black)++; used_s[secret[i]]++; used_g[guess[i]]++; }
    }
    for (int i = 0; i < n; i++) {
        if (secret[i] == guess[i]) continue;
        used_s[secret[i]]++;
        used_g[guess[i]]++;
    }
    for (int c = 1; c <= 6; c++) {
        int a = used_s[c], b = used_g[c];
        *white += a < b ? a : b;
    }
    *white -= *black;
}

static void show(const int *cards, int n) {
    for (int i = 0; i < n; i++) printf("%d ", cards[i]);
    puts("");
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const int secret[4] = { 1, 2, 3, 4 };
    int demo_guesses[][4] = { { 1, 3, 3, 4 }, { 1, 2, 4, 3 }, { 1, 2, 3, 4 } };
    puts("Secret: 1 2 3 4");
    for (int turn = 0; turn < 10; turn++) {
        int guess[4];
        if (demo) {
            if (turn >= (int)(sizeof demo_guesses / sizeof demo_guesses[0])) break;
            memcpy(guess, demo_guesses[turn], sizeof guess);
            printf("guess: ");
            show(guess, 4);
        } else {
            for (int i = 0; i < 4; i++)
                guess[i] = prompt_int("colour (1-6):", 1, 6);
        }
        int black, white;
        score(secret, guess, 4, &black, &white);
        printf(" -> %d black, %d white\n", black, white);
        if (black == 4) { puts("Cracked!"); return 0; }
    }
    puts("Out of guesses.");
    return 0;
}
