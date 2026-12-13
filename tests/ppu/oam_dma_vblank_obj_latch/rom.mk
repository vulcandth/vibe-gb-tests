hold_rom := oam_dma_vblank_obj_latch_measure-v1-cgb-agb
ROMS += $(hold_rom).gbc
CHECKS += check-hold
build/$(hold_rom).o: SOURCE := tests/ppu/oam_dma_vblank_obj_latch/measure.asm
build/$(hold_rom).o: tests/ppu/oam_dma_vblank_obj_latch/measure.asm build/font.bin
build/$(hold_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA HOLD 01"
.PHONY: check-hold
check-hold: build/$(hold_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA HOLD 01"

hold_verify := oam_dma_vblank_obj_latch_verify-v1-cgbBCD-agb
ROMS += $(hold_verify).gbc
CHECKS += check-hold_verify
build/$(hold_verify).o: SOURCE := tests/ppu/oam_dma_vblank_obj_latch/verify.asm
build/$(hold_verify).o: tests/ppu/oam_dma_vblank_obj_latch/verify.asm build/font.bin
build/$(hold_verify).gbc: HEADER := -C -m 0 -r 0 -t "DMA HOLD VERIFY"
.PHONY: check-hold_verify
check-hold_verify: build/$(hold_verify).gbc
	$(PYTHON) tools/check_header.py $< "DMA HOLD VERIFY"
	$(PYTHON) tools/check_dma_screen.py HOLD
