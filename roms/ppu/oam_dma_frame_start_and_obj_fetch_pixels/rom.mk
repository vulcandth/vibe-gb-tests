pixel_dir := roms/ppu/oam_dma_frame_start_and_obj_fetch_pixels
pixel_rom := oam_dma_frame_start_and_obj_fetch_pixels_measure-v1-cgb-agb
ROMS += $(pixel_rom).gbc
CHECKS += check-oam-dma-pixels
build/$(pixel_rom).o: SOURCE := $(pixel_dir)/main.asm
build/$(pixel_rom).o: $(pixel_dir)/main.asm build/font.bin
build/$(pixel_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA OBJ PIXELS"
.PHONY: check-oam-dma-pixels
check-oam-dma-pixels: build/$(pixel_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA OBJ PIXELS"
