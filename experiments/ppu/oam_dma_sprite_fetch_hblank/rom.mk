hblank_dir := experiments/ppu/oam_dma_sprite_fetch_hblank
hblank_measure := oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb
hblank_verify := oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb
hblank_targets := $(addprefix build/,$(hblank_measure) $(hblank_verify))
ROMS += $(addsuffix .gbc,$(hblank_measure) $(hblank_verify))
CHECKS += check-oam-dma-sprite-hblank

$(addsuffix .o,$(hblank_targets)): $(hblank_dir)/main.asm build/font.bin
build/$(hblank_measure).gbc: HEADER := -C -m 0 -r 0 -t "DMA HBL MEASURE"
build/$(hblank_verify).gbc: HEADER := -C -m 0 -r 0 -t "DMA HBL VERIFY"

.PHONY: check-oam-dma-sprite-hblank
check-oam-dma-sprite-hblank: $(addsuffix .gbc,$(hblank_targets))
	$(PYTHON) tools/check_header.py build/$(hblank_measure).gbc "DMA HBL MEASURE"
	$(PYTHON) tools/check_header.py build/$(hblank_verify).gbc "DMA HBL VERIFY"
	$(PYTHON) $(hblank_dir)/tests/check_hardware.py
build/$(hblank_measure).o: SOURCE := measure/ppu/oam_dma_sprite_fetch_hblank/main.asm
build/$(hblank_measure).o: measure/ppu/oam_dma_sprite_fetch_hblank/main.asm
build/$(hblank_verify).o: SOURCE := verify/ppu/oam_dma_sprite_fetch_hblank/main.asm
build/$(hblank_verify).o: verify/ppu/oam_dma_sprite_fetch_hblank/main.asm
