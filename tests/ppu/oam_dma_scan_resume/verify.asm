DEF VERIFY_TRIAL EQU 1
INCLUDE "tests/ppu/oam_dma_scan_resume/measure.asm"

Expected: db 0, $0d, $0d, $0d, $0a, $07, $07
ASSERT @ - Expected == SIZE
PassLine: db "PASS TIME SCAN",10,0
FailLine: db "FAIL TIME SCAN",10,0
