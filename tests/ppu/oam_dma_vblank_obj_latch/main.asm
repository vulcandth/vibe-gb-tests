; Crystal. Only the tile byte of the last sprite fetched on LY143
; varies. As a Y coordinate, 9..16 would overlap LY0. Flags $09 would
; put a sprite at screen X=1. The incoming sprite list is empty.
SECTION "VBlank latch", ROM0
HoldTest:
    dw HoldTitle,HoldLabels,HoldInit,HoldPrepare,HoldLive
    db 0,144,1
HoldTitle: db "HOLD 01",0
HoldLabels: db "CTRL",0,"08",0,"09",0,"0D",0,"10",0,"11",0
HoldTiles: db 13,8,9,13,16,17
HoldPhases:
    REPT CASES
        phase 434,2
    ENDR
HoldInit:
    ld a,$7e
    FOR row,8
        ld [$8000+row*2],a
    ENDR
    ld hl,wOld+9*4
    ld [hl],156
    inc hl
    ld [hl],112
    inc hl
    inc hl
    ld [hl],9
    ret
HoldPrepare:
    ld a,[wCase]
    ld e,a
    ld d,0
    ld hl,HoldTiles
    add hl,de
    ld a,[hl]
    ld [wOld+9*4+2],a
    ld a,152
    ldh [LYC],a
    ld hl,HoldPhases
    call Phase
.wait:
    ldh a,[LY]
    cp 140
    jr nz,.wait
    ret
HoldLive:
    ld a,3
    ld [wCase],a
    jp Trial
