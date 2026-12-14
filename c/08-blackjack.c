/* 08 — Blackjack */
#include "common.h"

static int hand_value(const int *cards, int n) {
    int total = 0, aces = 0;
    for (int i = 0; i < n; i++) {
        total += cards[i];
        if (cards[i] == 11) aces++;
    }
    while (total > 21 && aces > 0) { total -= 10; aces--; }
    return total;
}

static void show(const char *who, const int *cards, int n) {
    printf("%s:", who);
    for (int i = 0; i < n; i++) printf(" %d", cards[i]);
    printf("  (%d)\n", hand_value(cards, n));
}

static void play(int *deck, int deck_n, int demo) {
    int player[16], dealer[16];
    int pn = 0, dn = 0, next = 4;

    player[pn++] = deck[0];
    player[pn++] = deck[1];
    dealer[dn++] = deck[2];
    dealer[dn++] = deck[3];

    show("player", player, pn);
    show("dealer", dealer, dn);

    for (;;) {
        int v = hand_value(player, pn);
        if (v > 21) { puts("Player busts."); return; }
        char action;
        if (demo) {
            action = 's';
            puts("player stands");
        } else {
            action = prompt_char("Hit or stand (h/s):", "hs");
        }
        if (action == 's') break;
        if (next >= deck_n) { puts("Deck empty."); break; }
        player[pn++] = deck[next++];
        show("player", player, pn);
    }

    while (hand_value(dealer, dn) < 17 && next < deck_n) {
        dealer[dn++] = deck[next++];
        show("dealer", dealer, dn);
    }

    int p = hand_value(player, pn), d = hand_value(dealer, dn);
    printf("Final: player %d vs dealer %d — ", p, d);
    if (d > 21) puts("player wins (dealer bust)");
    else if (p > d) puts("player wins");
    else if (d > p) puts("dealer wins");
    else puts("push");
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int deck[] = { 11, 6, 10, 5, 7, 3, 9, 2 };
    int n = ARRAY_LEN(deck);
    if (!demo) {
        srand((unsigned)time(NULL));
        for (int i = n - 1; i > 0; i--) {
            int j = rand() % (i + 1);
            int t = deck[i]; deck[i] = deck[j]; deck[j] = t;
        }
        n = 8;
    }
    play(deck, n, demo);
    return 0;
}
