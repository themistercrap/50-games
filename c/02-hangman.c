/* 02 — Hangman */
#include "common.h"

static const char *WORDS[] = { "nixos", "flake", "derivation", "terminal", "compiler" };

static int play(const char *word, int demo) {
    size_t n = strlen(word);
    char shown[64];
    char guessed[64] = "";
    int misses = 0;
    const int max_misses = 6;
    const char *script = "zxqaeions";

    for (size_t i = 0; i < n; i++) shown[i] = '_';
    shown[n] = '\0';

    printf("Word: ");
    for (size_t i = 0; i < n; i++) printf("%c ", shown[i]);
    printf(" (%zu letters)\n", n);

    for (;;) {
        int solved = 1;
        for (size_t i = 0; i < n; i++) if (shown[i] == '_') solved = 0;
        if (solved) { puts("You saved the word!"); return 1; }
        if (misses >= max_misses) { puts("Out of lives."); return 0; }

        char g;
        if (demo) {
            g = script[0];
            script++;
            if (!g) { puts("Demo ran out of guesses."); return 0; }
            printf("guess: %c\n", g);
        } else {
            g = prompt_char("Guess a letter:", "abcdefghijklmnopqrstuvwxyz");
        }
        if (strchr(guessed, g)) { puts("Already guessed."); continue; }
        size_t gl = strlen(guessed);
        guessed[gl] = g;
        guessed[gl + 1] = '\0';

        int hit = 0;
        for (size_t i = 0; i < n; i++) {
            if (word[i] == g) { shown[i] = g; hit = 1; }
        }
        if (!hit) misses++;
        printf("%s  ", hit ? "hit " : "miss");
        for (size_t i = 0; i < n; i++) printf("%c ", shown[i]);
        printf(" (%d/%d misses)\n", misses, max_misses);
    }
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    srand(demo ? 42u : (unsigned)time(NULL));
    const char *word = demo ? "nixos" : WORDS[rand() % ARRAY_LEN(WORDS)];
    play(word, demo);
    return 0;
}
