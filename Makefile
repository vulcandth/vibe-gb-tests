.DEFAULT_GOAL := all
RGBASM ?= rgbasm
RGBLINK ?= rgblink
RGBFIX ?= rgbfix
PYTHON ?= python3

# Each cartridge registers its images, assembly entry point and header flags.
include $(sort $(wildcard tests/*/*/rom.mk))
include $(sort $(wildcard dev/*/rom.mk))
images := $(addprefix build/,$(ROMS))

.PHONY: all check verify-release clean
all: $(images)

build:
	mkdir -p $@

build/font.bin: tools/font.py | build
	$(PYTHON) $< $@

$(addsuffix .o,$(basename $(images))): build/%.o: Makefile | build
	$(RGBASM) -Wall -Werror $(DEFINES) -MP -M $@.deps -o $@ $(SOURCE)

define link_rom
$(RGBLINK) -p 0 -n build/$*.sym -m build/$*.map -o $@ $<
$(RGBFIX) -v -p 0 $(HEADER) $@
endef

build/%.gbc: build/%.o
	$(link_rom)

build/%.gb: build/%.o
	$(link_rom)

check: all $(CHECKS)

verify-release: check
	$(PYTHON) tools/package.py

clean:
	rm -rf build dist

-include $(wildcard build/*.o.deps)
