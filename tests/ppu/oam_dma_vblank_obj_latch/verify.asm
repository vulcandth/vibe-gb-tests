DEF VERIFY_TRIAL EQU 1
INCLUDE "tests/ppu/oam_dma_vblank_obj_latch/measure.asm"

Expected: db 0, $06, $06, $16, $16, $16, $06
ASSERT @ - Expected == SIZE
PassLine: db "PASS TIME HOLD",10,0
FailLine: db "FAIL TIME HOLD",10,0
