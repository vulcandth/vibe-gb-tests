RGBASM ?= rgbasm
RGBLINK ?= rgblink
RGBFIX ?= rgbfix
PYTHON ?= python3
ROM := build/oam-dma-survey.gbc

.PHONY: all check
all: $(ROM)

build:
	mkdir -p $@

build/font.bin: tools/font.py | build
	$(PYTHON) $< $@

build/survey.o: build/font.bin src/main.asm src/probes.asm src/display.asm | build
	$(RGBASM) -Wall -Werror -o $@ src/main.asm

$(ROM): build/survey.o
	$(RGBLINK) -p 0 -n build/survey.sym -m build/survey.map -o $@ $<
	$(RGBFIX) -v -C -m 0 -r 0 -p 0 -t "OAM DMA SURVEY" $@

check: $(ROM)
	$(PYTHON) tools/check_rom.py $(ROM)

.PHONY: verify-release
verify-release: check
	cmp $(ROM) dist/oam-dma-survey-v1.gbc
	cd dist && sha256sum -c SHA256SUMS
