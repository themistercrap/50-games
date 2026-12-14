/* 12 — Rock, Paper, Scissors */
#include "common.h"

static const char *NAMES[] = { "rock", "paper", "scissors" };

static int beats(int a, int b) {
    return (a == 0 && b == 2) || (a == 1 && b == 0) || (a == 2 && b == 1);
}

static int result(int you, int cpu) {
    if (beats(you, cpu)) return 1;
    if (beats(cpu, you)) return -1;
    return 0;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    int demo_you[] = { 0, 1, 2, 0, 2, 1, 2 };
    int demo_cpu[] = { 2, 2, 1, 1, 2, 0, 0 };
    int you = 0, cpu = 0;
    int rounds = demo ? (int)(sizeof demo_you / sizeof demo_you[0]) : 7;

    srand(demo ? 42u : (unsigned)time(NULL));
    for (int i = 0; i < rounds; i++) {
        int a, b;
        if (demo) { a = demo_you[i]; b = demo_cpu[i]; }
        else {
            a = prompt_int("0=rock 1=paper 2=scissors:", 0, 2);
            b = rand() % 3;
        }
        int r = result(a, b);
        if (r > 0) you++;
        else if (r < 0) cpu++;
        printf("you: %s  cpu: %s  -> %s   (%d-%d)\n",
               NAMES[a], NAMES[b], r > 0 ? "win" : r < 0 ? "loss" : "draw", you, cpu);
        if (!demo && (you == 3 || cpu == 3)) break;
    }
    printf("Final: you %d - %d cpu — %s\n", you, cpu,
           you > cpu ? "you win" : cpu > you ? "cpu wins" : "tie");
    return 0;
}
