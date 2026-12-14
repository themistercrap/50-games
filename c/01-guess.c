/* 01 — Guess the Number */
#include "common.h"

static void play(int secret, int demo) {
    int lo = 1, hi = 100, guesses = 0;
    if (demo) printf("Secret number: %d\n", secret);
    else puts("I picked a number between 1 and 100. Can you guess it?");

    for (;;) {
        int guess;
        if (demo) {
            guess = (lo + hi) / 2;
            printf("guess #%d: %d\n", guesses + 1, guess);
        } else {
            guess = prompt_int("Your guess:", 1, 100);
        }
        guesses++;
        if (guess < secret) {
            puts("Too low.");
            lo = guess + 1;
        } else if (guess > secret) {
            puts("Too high.");
            hi = guess - 1;
        } else {
            printf("Correct! Found in %d guesses.\n", guesses);
            return;
        }
    }
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    srand(demo ? 42u : (unsigned)time(NULL));
    int secret = demo ? 42 : 1 + rand() % 100;
    play(secret, demo);
    return 0;
}
