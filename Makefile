.DEFAULT_GOAL := all
RGBASM ?= rgbasm
RGBLINK ?= rgblink
RGBFIX ?= rgbfix
PYTHON ?= python3

# Each cartridge registers its images, assembly entry point and header flags.
include $(sort $(wildcard roms/*/*/rom.mk))
images := $(addprefix build/,$(ROMS))

.PHONY: all check verify-release
all: $(images)

build:
	mkdir -p $@

build/font.bin: tools/font.py | build
	$(PYTHON) $< $@

$(addsuffix .o,$(basename $(images))): build/%.o: | build
	$(RGBASM) -Wall -Werror $(DEFINES) -M $(@:.o=.d) -o $@ $(SOURCE)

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
	@set -e; for rom in $(ROMS); do cmp "build/$$rom" "dist/$$rom"; done
	cd dist && sha256sum -c SHA256SUMS

-include $(wildcard build/*.d)
