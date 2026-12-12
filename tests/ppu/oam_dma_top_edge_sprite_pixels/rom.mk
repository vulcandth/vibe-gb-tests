top_dir := tests/ppu/oam_dma_top_edge_sprite_pixels
top_rom := oam_dma_top_edge_sprite_pixels_measure-v1-cgb-agb
ROMS += $(top_rom).gbc
CHECKS += check-top-edge
build/$(top_rom).o: SOURCE := $(top_dir)/measure.asm
build/$(top_rom).o: $(top_dir)/measure.asm $(top_dir)/main.asm build/font.bin
build/$(top_rom).gbc: HEADER := -c -m 0 -r 0 -t "TOP EDGE 01"
.PHONY: check-top-edge
check-top-edge: build/$(top_rom).gbc
	$(PYTHON) tools/check_header.py $< "TOP EDGE 01" --cgb-enhanced
