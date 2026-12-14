/* 07 — Snake */
#include "common.h"

#define W 6
#define H 6
#define MAXLEN 64

typedef struct { int x, y; } Cell;

static Cell body[MAXLEN];
static int len;
static Cell food;
static Cell foods[8];
static int food_count;
static int score;

static int on_body(int x, int y) {
    for (int i = 0; i < len; i++) if (body[i].x == x && body[i].y == y) return 1;
    return 0;
}

static void place_next_food(void) {
    if (food_count > 0) food = foods[--food_count];
}

static void render(void) {
    printf("score=%d\n", score);
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            if (x == body[0].x && y == body[0].y) printf("O ");
            else if (on_body(x, y)) printf("o ");
            else if (x == food.x && y == food.y) printf("* ");
            else printf(". ");
        }
        puts("");
    }
    puts("");
}

static int step(char dir) {
    Cell head = body[0];
    Cell next = head;
    if (dir == 'w') next.y--;
    else if (dir == 's') next.y++;
    else if (dir == 'a') next.x--;
    else if (dir == 'd') next.x++;
    else return 1;

    int eat = (next.x == food.x && next.y == food.y);
    int tail = len - 1;
    int hitting_tail = (next.x == body[tail].x && next.y == body[tail].y);
    if (next.x < 0 || next.x >= W || next.y < 0 || next.y >= H) return 0;
    if (on_body(next.x, next.y) && !(hitting_tail && !eat)) return 0;

    for (int i = len - 1; i > 0; i--) body[i] = body[i - 1];
    body[0] = next;
    if (eat) {
        if (len < MAXLEN) len++;
        score++;
        place_next_food();
        if (food_count == 0) { food.x = food.y = -1; }
    }
    return 1;
}

static int bfs_hint(char *out) {
    /* Greedy demo pilot: prefer horizontal, then vertical, avoiding walls. */
    Cell head = body[0];
    int dx = food.x - head.x;
    int dy = food.y - head.y;
    if (dx > 0 && head.x + 1 < W) { *out = 'd'; return 1; }
    if (dx < 0 && head.x > 0) { *out = 'a'; return 1; }
    if (dy > 0 && head.y + 1 < H) { *out = 's'; return 1; }
    if (dy < 0 && head.y > 0) { *out = 'w'; return 1; }
    return 0;
}

int main(int argc, char **argv) {
    int demo = is_demo(argc, argv);
    len = 2;
    body[0] = (Cell){ 1, 1 };
    body[1] = (Cell){ 0, 1 };
    score = 0;
    food_count = 0;
    foods[food_count++] = (Cell){ 4, 4 };
    foods[food_count++] = (Cell){ 4, 3 };
    food = (Cell){ 1, 2 };

    render();
    if (demo) {
        char route[] = "ssddddww";
        for (int i = 0; route[i]; i++) {
            printf("move %c\n", route[i]);
            if (!step(route[i])) { puts("Snake crashed."); render(); return 0; }
            render();
        }
        if (food_count == 0 && score == 2) puts("Snake ate both snacks!");
        else puts("Demo ended.");
    } else {
        while (1) {
            char d = prompt_char("Move (w/a/s/d, q to quit):", "wasdq");
            if (d == 'q') break;
            if (!step(d)) { puts("You crashed!"); render(); return 0; }
            render();
        }
    }
    (void)bfs_hint;
    return 0;
}
