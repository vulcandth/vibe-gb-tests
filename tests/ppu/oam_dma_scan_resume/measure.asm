DEF PAGES EQU 1
INCLUDE "lib/dma_trials.asm"
INCLUDE "tests/ppu/oam_dma_scan_resume/main.asm"

SECTION "Test list", ROM0
Tests: dw ScanTest
ASSERT @ - Tests == PAGES * 2
