top_dir := tests/ppu/oam_dma_top_edge_sprite_pixels
top_rom := oam_dma_top_edge_sprite_pixels_measure-v1-cgb-agb
top_verify := oam_dma_top_edge_sprite_pixels_verify-v1-cgbBCD-agb
ROMS += $(top_rom).gbc $(top_verify).gbc
CHECKS += check-top-edge
build/$(top_rom).o: SOURCE := $(top_dir)/measure.asm
build/$(top_rom).o: $(top_dir)/measure.asm $(top_dir)/main.asm build/font.bin
build/$(top_rom).gbc: HEADER := -c -m 0 -r 0 -t "TOP EDGE 01"
build/$(top_verify).o: SOURCE := $(top_dir)/verify.asm
build/$(top_verify).o: $(top_dir)/verify.asm $(top_dir)/main.asm build/font.bin
build/$(top_verify).gbc: HEADER := -c -m 0 -r 0 -t "TOP EDGE VERIFY"
.PHONY: check-top-edge
check-top-edge: build/$(top_rom).gbc build/$(top_verify).gbc
	$(PYTHON) tools/check_header.py $< "TOP EDGE 01" --cgb-enhanced
	$(PYTHON) tools/check_header.py build/$(top_verify).gbc "TOP EDGE VERIFY" --cgb-enhanced
	$(PYTHON) $(top_dir)/check_verifier.py
