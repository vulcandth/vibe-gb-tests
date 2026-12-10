slot_dir := roms/ppu/oam_dma_release_sprite_selection
slot_rom := oam_dma_release_sprite_selection_measure-v1-cgb-agb
ROMS += $(slot_rom).gbc
CHECKS += check-oam-dma-slot
build/$(slot_rom).o: SOURCE := $(slot_dir)/main.asm
build/$(slot_rom).o: $(slot_dir)/main.asm build/font.bin
build/$(slot_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA SLOT SELECT"
.PHONY: check-oam-dma-slot
check-oam-dma-slot: build/$(slot_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA SLOT SELECT"
	$(PYTHON) $(slot_dir)/check_capture.py $(slot_dir)/reference/vibe.serial --expect-summary 'A Y 4F49' 'B Y 4F49' 'C Y 4F49'
	$(PYTHON) $(slot_dir)/check_capture.py $(slot_dir)/reference/sameboy.serial --expect-summary 'A N 0F66' 'B N 0F66' 'C N 0F66'
