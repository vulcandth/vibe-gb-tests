fetch_dir := tests/ppu/oam_dma_obj_tile_fetch
fetch_rom := oam_dma_obj_tile_fetch_measure-v1-cgb-agb
fetch_verify := oam_dma_obj_tile_fetch_verify-v1-cgbBCD-agb
fetch_source := oam_dma_obj_tile_source_measure-v1-cgb-agb
ROMS += $(fetch_source).gbc $(fetch_rom).gbc $(fetch_verify).gbc
CHECKS += check-obj-fetch
build/$(fetch_rom).o: SOURCE := $(fetch_dir)/measure.asm
build/$(fetch_rom).o: $(fetch_dir)/measure.asm $(fetch_dir)/main.asm build/font.bin
build/$(fetch_rom).gbc: HEADER := -C -m 0 -r 0 -t "OBJ BUS 01"
build/$(fetch_verify).o: SOURCE := $(fetch_dir)/verify.asm
build/$(fetch_verify).o: $(fetch_dir)/verify.asm $(fetch_dir)/main.asm build/font.bin
build/$(fetch_verify).gbc: HEADER := -C -m 0 -r 0 -t "OBJ BUS VERIFY"
build/$(fetch_source).o: SOURCE := $(fetch_dir)/source.asm
build/$(fetch_source).o: $(fetch_dir)/source.asm $(fetch_dir)/main.asm build/font.bin
build/$(fetch_source).gbc: HEADER := -C -m 0 -r 0 -t "OBJ MAP 01"
.PHONY: check-obj-fetch
check-obj-fetch: build/$(fetch_rom).gbc build/$(fetch_source).gbc build/$(fetch_verify).gbc
	$(PYTHON) tools/check_header.py $< "OBJ BUS 01"
	$(PYTHON) tools/check_header.py build/$(fetch_verify).gbc "OBJ BUS VERIFY"
	$(PYTHON) $(fetch_dir)/check_verifier.py
	$(PYTHON) tools/check_header.py build/$(fetch_source).gbc "OBJ MAP 01"

map_verify := oam_dma_obj_tile_source_verify-v1-cgbBCD-agb
ROMS += $(map_verify).gbc
CHECKS += check-map_verify
build/$(map_verify).o: SOURCE := tests/ppu/oam_dma_obj_tile_fetch/source_verify.asm
build/$(map_verify).o: tests/ppu/oam_dma_obj_tile_fetch/source_verify.asm build/font.bin
build/$(map_verify).gbc: HEADER := -C -m 0 -r 0 -t "DMA MAP VERIFY"
.PHONY: check-map_verify
check-map_verify: build/$(map_verify).gbc
	$(PYTHON) tools/check_header.py $< "DMA MAP VERIFY"
	$(PYTHON) tools/check_dma_screen.py MAP

tag_rom := oam_dma_obj_fetch_latch_measure-v1-cgb-agb
tag_verify := oam_dma_obj_fetch_latch_verify-v1-cgbBCD-agb
ROMS += $(tag_rom).gbc $(tag_verify).gbc
CHECKS += check-tag
build/$(tag_rom).o: SOURCE := $(fetch_dir)/tag.asm
build/$(tag_rom).o: $(fetch_dir)/tag.asm build/font.bin
build/$(tag_rom).gbc: HEADER := -C -m 0 -r 0 -t "OBJ TAG 01"
build/$(tag_verify).o: SOURCE := $(fetch_dir)/tag_verify.asm
build/$(tag_verify).o: $(fetch_dir)/tag_verify.asm build/font.bin
build/$(tag_verify).gbc: HEADER := -C -m 0 -r 0 -t "OBJ TAG VERIFY"
.PHONY: check-tag
check-tag: build/$(tag_rom).gbc build/$(tag_verify).gbc
	$(PYTHON) tools/check_header.py $< "OBJ TAG 01"
	$(PYTHON) tools/check_header.py build/$(tag_verify).gbc "OBJ TAG VERIFY"
	$(PYTHON) tools/check_dma_screen.py TAG
