#ifndef GAMES_COMMON_H
#define GAMES_COMMON_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define ARRAY_LEN(a) ((int)(sizeof(a) / sizeof((a)[0])))

static inline int is_demo(int argc, char **argv) {
    return argc > 1 && strcmp(argv[1], "--demo") == 0;
}

static inline void read_line(char *buf, size_t n) {
    if (fgets(buf, (int)n, stdin) == NULL) {
        buf[0] = '\0';
        return;
    }
    size_t len = strlen(buf);
    if (len && buf[len - 1] == '\n') {
        buf[len - 1] = '\0';
    } else {
        int c;
        while ((c = getchar()) != '\n' && c != EOF) { }
    }
}

static inline int prompt_int(const char *msg, int lo, int hi) {
    char buf[64];
    for (;;) {
        printf("%s ", msg);
        fflush(stdout);
        read_line(buf, sizeof buf);
        char *end = NULL;
        long v = strtol(buf, &end, 10);
        if (end != buf && v >= lo && v <= hi) return (int)v;
        puts("Invalid input, try again.");
    }
}

static inline char prompt_char(const char *msg, const char *allowed) {
    char buf[64];
    for (;;) {
        printf("%s ", msg);
        fflush(stdout);
        read_line(buf, sizeof buf);
        if (buf[0] && strchr(allowed, buf[0])) return buf[0];
        puts("Invalid input, try again.");
    }
}

#endif
