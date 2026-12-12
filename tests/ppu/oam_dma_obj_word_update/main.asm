; Yellow. An update to the word supplying a sprite fetch can change
; the tile number, Y flip, or both. Give each combination its own ink.
SECTION "Word update", ROM0
LaneTest:
    dw LaneTitle,LaneLabels,LaneInit,LanePrepare,LaneLive
    db 112,0,0
LaneTitle: db "LANE 01",0
LaneLabels: db "CTRL",0,"106",0,"110",0,"114",0,"118",0,"122",0
LanePhases:
    phase 114,0
    FOR t,106,123,4
        phase t,0
    ENDR
LaneInit:
    ld a,$7e
    ld [$8000+52*16+8],a
    ld [$8000+53*16+8],a
    ; Second word, bank 0. Old attributes select row 4.
    ld a,$3c
    ld [$8000+4*16+8],a
    ld a,$66
    ld [$8000+5*16+8],a
    ld a,$81
    ld [$8000+4*16+6],a
    ld a,$c3
    ld [$8000+5*16+6],a
    ; First word, bank 1. Old attributes select row 3.
    ld a,1
    ldh [$ff4f],a
    ld a,$3c
    ld [$8000+1*16+6],a
    ld a,$66
    ld [$8000+8*16+6],a
    ld a,$81
    ld [$8000+1*16+8],a
    ld a,$c3
    ld [$8000+8*16+8],a
    xor a
    ldh [$ff4f],a
    ld hl,wOld
    ld de,.old
    ld b,32
    call Copy
    ld hl,wNew
    ld de,.new
    ld b,32
    jp Copy
.old:
    REPT 8
        db 1,$48,4,0
    ENDR
.new:
    REPT 8
        db 8,$08,5,$40
    ENDR
LanePrepare:
    ld a,[wTarget]
    ldh [LYC],a
    add 12
    FOR base, 0, 2
        IF base
            ld hl,wNew+8*4
        ELSE
            ld hl,wOld+8*4
        ENDC
        FOR x, 0, 2
            ld [hli],a
            ld [hl],8+8*x
            inc hl
            ld [hl],52+x
            inc hl
            inc hl
        ENDR
    ENDR
    ld hl,LanePhases
    jp Phase

LaneLive:
    FOR i,CASES
        ld a,i
        ld [wCase],a
        FOR offset, 2
            ld a,36+16*i+8*offset
            call RepeatTrial
        ENDR
    ENDR
    ret
