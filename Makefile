OSKEL ?= oskel
OSKELINT ?= oskelint
OSKEL_FMT ?= oskel-fmt
SRC := src/main.oskl $(wildcard src/econova/*.oskl)
TESTS := $(wildcard tests/*_test.oskl)

export OSKEL_MODULE_ROOT := $(CURDIR)/src
ifneq ($(wildcard $(CURDIR)/../Oskel/std),)
OSKEL_STDLIB ?= $(CURDIR)/../Oskel/std
else ifneq ($(wildcard $(CURDIR)/../../Oskel/std),)
OSKEL_STDLIB ?= $(CURDIR)/../../Oskel/std
endif
export OSKEL_STDLIB

.PHONY: demo run test check fmt lint native clean

demo:
	$(OSKEL) src/main.oskl demo

run:
	$(OSKEL) src/main.oskl $(ARGS)

test:
	OSKEL=$(OSKEL) ./run_tests.sh

check:
	$(OSKEL) -c src/main.oskl

fmt:
	$(OSKEL_FMT) $(SRC) $(TESTS)

lint:
	$(OSKELINT) --enable truthy-condition $(SRC) $(TESTS)

native:
	$(OSKEL) build src/main.oskl --mode hosted -o econova

clean:
	rm -f econova
