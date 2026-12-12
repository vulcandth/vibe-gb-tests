DEF PAGES EQU 1
INCLUDE "lib/dma_trials.asm"
INCLUDE "tests/ppu/oam_dma_vblank_obj_latch/main.asm"

SECTION "Test list", ROM0
Tests: dw HoldTest
ASSERT @ - Tests == PAGES * 2
