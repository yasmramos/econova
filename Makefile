OSKEL ?= oskel
OSKELP ?= oskelp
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

.PHONY: demo run test check fmt fmt-check lint native dashboard dashboard-check dashboard-smoke dashboard-native ci clean

demo:
	$(OSKEL) src/main.oskl demo

run:
	$(OSKEL) src/main.oskl $(ARGS)

test:
	$(OSKELP) test

check:
	$(OSKEL) -c src/main.oskl
	$(OSKEL) -c src/econova/ui_main.oskl

fmt:
	$(OSKEL_FMT) $(SRC) $(TESTS)

fmt-check:
	$(OSKEL_FMT) --check $(SRC) $(TESTS)

lint:
	$(OSKELINT) --enable truthy-condition $(SRC) $(TESTS)

native:
	$(OSKEL) build src/main.oskl --mode hosted -o econova

dashboard:
	$(OSKEL) src/econova/ui_main.oskl

dashboard-check:
	$(OSKEL) tests/dashboard_ui_test.oskl

dashboard-smoke:
	SDL_VIDEODRIVER=dummy $(OSKEL) src/econova/ui_main.oskl --frames 1

dashboard-native:
	$(OSKEL) build src/econova/ui_main.oskl -o econova-ui

ci: fmt-check check lint test

clean:
	rm -f econova econova-ui
