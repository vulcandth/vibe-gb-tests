hold_rom := oam_dma_vblank_obj_latch_measure-v1-cgb-agb
ROMS += $(hold_rom).gbc
CHECKS += check-hold
build/$(hold_rom).o: SOURCE := tests/ppu/oam_dma_vblank_obj_latch/measure.asm
build/$(hold_rom).o: tests/ppu/oam_dma_vblank_obj_latch/measure.asm build/font.bin
build/$(hold_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA HOLD 01"
.PHONY: check-hold
check-hold: build/$(hold_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA HOLD 01"
