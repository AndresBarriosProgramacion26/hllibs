.PHONY: all build test clean

HLC ?= hlc

all: build

build:
	mkdir -p build
	$(HLC) build -c -O2 -o build/hl_pg.o

test:
	$(HLC) test tests/

clean:
	rm -rf build
