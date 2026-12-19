OSKEL ?= oskel
OSKELP ?= oskelp
OSKELINT ?= oskelint
OSKEL_FMT ?= oskel-fmt
SRC := $(wildcard src/econova/*.oskl)
TESTS := $(wildcard tests/*_test.oskl)

export OSKEL_MODULE_ROOT := $(CURDIR)/src
ifneq ($(wildcard $(CURDIR)/../Oskel/std),)
OSKEL_STDLIB ?= $(CURDIR)/../Oskel/std
else ifneq ($(wildcard $(CURDIR)/../../Oskel/std),)
OSKEL_STDLIB ?= $(CURDIR)/../../Oskel/std
endif
ifneq ($(OSKEL_STDLIB),)
export OSKEL_STDLIB
endif

.PHONY: ui ui-dump ui-native native dashboard dashboard-check dashboard-smoke dashboard-native test check fmt fmt-check lint ci clean

ui:
	$(OSKEL) src/econova/ui_main.oskl

ui-dump:
	$(OSKEL) src/econova/ui_main.oskl --dump

ui-native:
	$(OSKEL) build src/econova/ui_main.oskl --mode hosted -o econova

native: ui-native

dashboard: ui

dashboard-check:
	$(OSKEL) tests/dashboard_ui_test.oskl

dashboard-smoke:
	SDL_VIDEODRIVER=dummy $(OSKEL) src/econova/ui_main.oskl --frames 1

dashboard-native: ui-native

test:
	$(OSKELP) test

check:
	$(OSKEL) -c src/econova/ui_main.oskl

fmt:
	$(OSKEL_FMT) $(SRC) $(TESTS)

fmt-check:
	$(OSKEL_FMT) --check $(SRC) $(TESTS)

lint:
	$(OSKELINT) --enable truthy-condition $(SRC) $(TESTS)

ci: fmt-check check lint test

clean:
	rm -f econova SDL3.dll skia_shim.dll
