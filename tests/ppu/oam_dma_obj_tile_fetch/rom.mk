fetch_dir := tests/ppu/oam_dma_obj_tile_fetch
fetch_rom := oam_dma_obj_tile_fetch_measure-v1-cgb-agb
ROMS += $(fetch_rom).gbc
CHECKS += check-obj-fetch
build/$(fetch_rom).o: SOURCE := $(fetch_dir)/measure.asm
build/$(fetch_rom).o: $(fetch_dir)/measure.asm $(fetch_dir)/main.asm build/font.bin
build/$(fetch_rom).gbc: HEADER := -C -m 0 -r 0 -t "OBJ BUS 01"
.PHONY: check-obj-fetch
check-obj-fetch: build/$(fetch_rom).gbc
	$(PYTHON) tools/check_header.py $< "OBJ BUS 01"
