triplet_rom := dma_triplet_measure-v1-cgb-agb
ROMS += $(triplet_rom).gbc
CHECKS += check-triplet
build/$(triplet_rom).o: SOURCE := dev/dma_triplet/measure.asm
build/$(triplet_rom).o: dev/dma_triplet/measure.asm build/font.bin
build/$(triplet_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA TRIPLET 01"
.PHONY: check-triplet
check-triplet: build/$(triplet_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA TRIPLET 01"
