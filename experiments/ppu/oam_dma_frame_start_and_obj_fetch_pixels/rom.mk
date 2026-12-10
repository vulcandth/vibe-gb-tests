pixel_dir := experiments/ppu/oam_dma_frame_start_and_obj_fetch_pixels
pixel_rom := oam_dma_frame_start_and_obj_fetch_pixels_measure-v1-cgb-agb
pixel_verify := oam_dma_frame_start_and_obj_fetch_pixels_verify-v1-cgbBCD-agb
ROMS += $(pixel_rom).gbc $(pixel_verify).gbc
CHECKS += check-oam-dma-pixels
build/$(pixel_rom).o build/$(pixel_verify).o: $(pixel_dir)/main.asm build/font.bin
build/$(pixel_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA OBJ PIXELS"
build/$(pixel_verify).gbc: HEADER := -C -m 0 -r 0 -t "DMA EDGE VERIFY"
.PHONY: check-oam-dma-pixels
check-oam-dma-pixels: build/$(pixel_rom).gbc build/$(pixel_verify).gbc
	$(PYTHON) tools/check_header.py $< "DMA OBJ PIXELS"
	$(PYTHON) tools/check_header.py build/$(pixel_verify).gbc "DMA EDGE VERIFY"
build/$(pixel_rom).o: SOURCE := measure/ppu/oam_dma_frame_start_and_obj_fetch_pixels/main.asm
build/$(pixel_rom).o: measure/ppu/oam_dma_frame_start_and_obj_fetch_pixels/main.asm
build/$(pixel_verify).o: SOURCE := verify/ppu/oam_dma_frame_start_and_obj_fetch_pixels/main.asm
build/$(pixel_verify).o: verify/ppu/oam_dma_frame_start_and_obj_fetch_pixels/main.asm
