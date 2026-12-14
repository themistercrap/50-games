/* 11 — Wordle */
#include "common.h"
#include <ctype.h>

static void score(const char *secret, const char *guess, char *marks) {
    int counts[26] = { 0 };
    for (int i = 0; i < 5; i++) {
        if (guess[i] == secret[i]) marks[i] = 'G';
        else { marks[i] = '.'; counts[secret[i] - 'a']++; }
    }
    marks[5] = '\0';
    for (int i = 0; i < 5; i++) {
        if (marks[i] == 'G') continue;
        int c = guess[i] - 'a';
        if (counts[c] > 0) { marks[i] = 'Y'; counts[c]--; }
    }
}

static int valid_word(const char *w) {
    if (strlen(w) != 5) return 0;
    for (int i = 0; i < 5; i++) if (!islower((unsigned char)w[i])) return 0;
    return 1;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    const char *secret = "nixos";
    const char *demo_guesses[] = { "crane", "nixos" };
    char line[64];
    puts("Secret word has five letters.");

    for (int turn = 0; turn < 6; turn++) {
        char guess[16];
        if (demo) {
            if (turn >= (int)(sizeof demo_guesses / sizeof demo_guesses[0])) break;
            strcpy(guess, demo_guesses[turn]);
            printf("guess: %s\n", guess);
        } else {
            for (;;) {
                printf("guess %d/6: ", turn + 1);
                fflush(stdout);
                read_line(line, sizeof line);
                if (valid_word(line)) { strcpy(guess, line); break; }
                puts("Enter five lowercase letters.");
            }
        }
        char marks[6];
        score(secret, guess, marks);
        printf("%s  %s\n", guess, marks);
        if (!strcmp(marks, "GGGGG")) { puts("Solved!"); return 0; }
    }
    puts("Better luck next time.");
    return 0;
}
