HLC ?= hlc
CPU ?= x86-64-v3
BIN ?= build/hlgrep

.PHONY: all build test bench install clean

all: build

build:
	@mkdir -p build
	$(HLC) --no-gc -O3 --cpu $(CPU) src/main.hln -o $(BIN)

test: build
	$(HLC) test tests/hlgrep_test.hln

bench: build
	./scripts/bench.sh

install: build
	install -Dm755 $(BIN) $(HOME)/.local/bin/hlgrep

clean:
	rm -rf build
