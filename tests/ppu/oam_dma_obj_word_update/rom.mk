lane_rom := oam_dma_obj_word_update_measure-v1-cgb-agb
ROMS += $(lane_rom).gbc
CHECKS += check-lane
build/$(lane_rom).o: SOURCE := tests/ppu/oam_dma_obj_word_update/measure.asm
build/$(lane_rom).o: tests/ppu/oam_dma_obj_word_update/measure.asm build/font.bin
build/$(lane_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA LANE 01"
.PHONY: check-lane
check-lane: build/$(lane_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA LANE 01"

lane_verify := oam_dma_obj_word_update_verify-v1-cgbBCD-agb
ROMS += $(lane_verify).gbc
CHECKS += check-lane_verify
build/$(lane_verify).o: SOURCE := tests/ppu/oam_dma_obj_word_update/verify.asm
build/$(lane_verify).o: tests/ppu/oam_dma_obj_word_update/verify.asm build/font.bin
build/$(lane_verify).gbc: HEADER := -C -m 0 -r 0 -t "DMA LANE VERIFY"
.PHONY: check-lane_verify
check-lane_verify: build/$(lane_verify).gbc
	$(PYTHON) tools/check_header.py $< "DMA LANE VERIFY"
	$(PYTHON) tools/check_dma_screen.py LANE
