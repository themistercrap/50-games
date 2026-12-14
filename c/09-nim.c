/* 09 — Nim */
#include "common.h"

static int nim_sum(const int *piles, int n) {
    int s = 0;
    for (int i = 0; i < n; i++) s ^= piles[i];
    return s;
}

static int best_move(const int *piles, int n, int *take) {
    int s = nim_sum(piles, n);
    for (int i = 0; i < n; i++) {
        if (piles[i] > 0 && (piles[i] ^ s) < piles[i]) {
            *take = piles[i] - (piles[i] ^ s);
            return i;
        }
    }
    return -1;
}

static void render(const int *piles, int n) {
    printf("[");
    for (int i = 0; i < n; i++) printf(" %d", piles[i]);
    printf(" ]  nim-sum=%d\n", nim_sum(piles, n));
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int piles[] = { 3, 4, 5 };
    int n = ARRAY_LEN(piles);
    char turn = 'P';

    render(piles, n);
    while (nim_sum(piles, n) != 0 || (piles[0] + piles[1] + piles[2]) > 0) {
        int take = 0, pile = -1;
        int total = piles[0] + piles[1] + piles[2];
        if (total == 0) break;

        if (turn == 'P') {
            if (demo) {
                int s = nim_sum(piles, n);
                pile = best_move(piles, n, &take);
                (void)s;
                printf("you take %d from pile %d\n", take, pile);
            } else {
                pile = prompt_int("pile (1-3):", 1, n) - 1;
                take = prompt_int("how many:", 1, piles[pile]);
            }
        } else {
            pile = best_move(piles, n, &take);
            if (pile < 0) { pile = 0; while (piles[pile] == 0) pile++; take = 1; }
            printf("computer takes %d from pile %d\n", take, pile);
        }
        piles[pile] -= take;
        render(piles, n);
        turn = turn == 'P' ? 'C' : 'P';
    }
    puts(turn == 'P' ? "Computer wins." : "You win!");
    return 0;
}
