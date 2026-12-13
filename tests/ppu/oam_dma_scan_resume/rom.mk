scan_rom := oam_dma_scan_resume_measure-v1-cgb-agb
ROMS += $(scan_rom).gbc
CHECKS += check-scan
build/$(scan_rom).o: SOURCE := tests/ppu/oam_dma_scan_resume/measure.asm
build/$(scan_rom).o: tests/ppu/oam_dma_scan_resume/measure.asm build/font.bin
build/$(scan_rom).gbc: HEADER := -C -m 0 -r 0 -t "DMA SCAN 01"
.PHONY: check-scan
check-scan: build/$(scan_rom).gbc
	$(PYTHON) tools/check_header.py $< "DMA SCAN 01"

scan_verify := oam_dma_scan_resume_verify-v1-cgbBCD-agb
ROMS += $(scan_verify).gbc
CHECKS += check-scan_verify
build/$(scan_verify).o: SOURCE := tests/ppu/oam_dma_scan_resume/verify.asm
build/$(scan_verify).o: tests/ppu/oam_dma_scan_resume/verify.asm build/font.bin
build/$(scan_verify).gbc: HEADER := -C -m 0 -r 0 -t "DMA SCAN VERIFY"
.PHONY: check-scan_verify
check-scan_verify: build/$(scan_verify).gbc
	$(PYTHON) tools/check_header.py $< "DMA SCAN VERIFY"
	$(PYTHON) tools/check_dma_screen.py SCAN
