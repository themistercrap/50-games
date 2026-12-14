CC ?= cc
CFLAGS ?= -O2 -std=c99 -Wall -Wextra -pedantic
BUILD := build
GAMES := $(patsubst c/%.c,$(BUILD)/%,$(wildcard c/*.c))

all: $(GAMES)

$(BUILD)/%: c/%.c
	@mkdir -p $(BUILD)
	$(CC) $(CFLAGS) -o $@ $<

demo: all
	@set -e; for g in $(GAMES); do echo "== $$g =="; ./$$g --demo > /dev/null; done
	@echo "all C games ran their demo successfully"

clean:
	rm -rf $(BUILD)

.PHONY: all demo clean
