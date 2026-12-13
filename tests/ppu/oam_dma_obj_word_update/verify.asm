DEF VERIFY_TRIAL EQU 1
INCLUDE "tests/ppu/oam_dma_obj_word_update/measure.asm"

Expected: db 0, $0d, $0d, $0d, $0d, $0d, $0d
ASSERT @ - Expected == SIZE
PassLine: db "PASS TIME LANE",10,0
FailLine: db "FAIL TIME LANE",10,0
