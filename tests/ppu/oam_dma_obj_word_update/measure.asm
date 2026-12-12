DEF PAGES EQU 1
INCLUDE "lib/dma_trials.asm"
INCLUDE "tests/ppu/oam_dma_obj_word_update/main.asm"

SECTION "Test list", ROM0
Tests: dw LaneTest
ASSERT @ - Tests == PAGES * 2
