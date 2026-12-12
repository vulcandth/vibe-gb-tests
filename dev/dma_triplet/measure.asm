DEF PAGES EQU 3
INCLUDE "lib/dma_trials.asm"
INCLUDE "tests/ppu/oam_dma_obj_word_update/main.asm"
INCLUDE "tests/ppu/oam_dma_scan_resume/main.asm"
INCLUDE "tests/ppu/oam_dma_vblank_obj_latch/main.asm"

SECTION "Test list", ROM0
Tests: dw LaneTest,ScanTest,HoldTest
ASSERT @ - Tests == PAGES * 2
