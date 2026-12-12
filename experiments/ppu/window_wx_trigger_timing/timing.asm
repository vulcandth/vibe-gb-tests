; Enter every trial from HALT with only VBlank enabled. B and C hold
; the WX values. HL selects the write slot, DE the later STAT read slot.
Trial:
    call CasePtr
    ld a,[hli]
    ld b,a
    ld a,[hli]
    ld c,a
    ld a,[hl]
    sub 21
    ld e,a
    add a
    add e
    ld e,a
    ld d,0
    ld hl,WriteSlots
    add hl,de
    push hl
    ld a,[wSample]
    xor SAMPLES-1 ; For samples 0..3 skip 3..0 NOPs, respectively.
    ld e,a
    ld hl,ReadSlots
    add hl,de
    ld d,h
    ld e,l
    pop hl
    xor a
    ldh [$ff0f],a
    ei
    halt
    nop
    di
    ret

; Count normal-speed M-cycles from LY=144. First restore WX=8 for
; rows 0..8, then set the old WX in HBlank immediately before row 9.
Probe:
    ld a,2
    ldh [$ff43],a
    ld a,$e3
    ldh [LCDC],a
    ld a,8
    ldh [WX],a
    ; IRQ entry + JP, three register setups, old WX load and store.
    REPT 18*114 + 86 - (5+4) - 3*5 - 4
        nop
    ENDR
    ld a,b
    ldh [WX],a
    ; LD A,C + JP HL + JP slot + LDH complete at 21 with no slot padding.
    REPT 114 - 86 + 21 - (1+1+4+3)
        nop
    ENDR
    ld a,c
    jp hl

; Equalize time after each write. Each slot is exactly three bytes.
WriteSlots:
    FOR t,21,26
        jp WriteAt{d:t}
    ENDR
    FOR t,21,26
WriteAt{d:t}:
        REPT t-21
            nop
        ENDR
        ldh [WX],a
        REPT 25-t
            nop
        ENDR
        jp AfterWrite
    ENDR
AfterWrite:
    ld h,d
    ld l,e
    ; From the common end (25), account for JP, copying DE, JP HL and LDH.
    REPT 62 - 25 - (4+2+1+3)
        nop
    ENDR
    jp hl
ReadSlots:
    REPT SAMPLES-1
        nop
    ENDR
    ldh a,[STAT]
    and 3
    ld [wMode],a
    ; Restore the same window position during HBlank on every case.
    ld a,7
    ldh [WX],a

    ; Only the Down view repeats the reverse write. It always runs
    ; with sample index zero, so the WX=7 restore ended at M-cycle 73.
    ld a,[wEdge]
    and a
    jp nz,RepeatEdge

    ; Starting in HBlank of LY 15, alternate the tile addressing
    ; mode. The window's row parity selects a solid left or right block.
    xor a
    ldh [$ff43],a
    REPT 6*114 - (4+1+3)
        nop
    ENDR
    ld a,$f3
    ld b,80
.line:
    ldh [LCDC],a
    xor $10
    REPT 114 - 3 - 2 - 1 - 3
        nop
    ENDR
    dec b
    jr nz,.line
    ld a,$93
    ldh [LCDC],a
    reti

; Repeat the 7 -> 8 transition through LY 72, with a white window
; over black BG. Each pair of writes is one scanline apart.
RepeatEdge:
    ld b,63
    REPT 114 - 73 + 23 - (4+1+4+2) - (2+3)
        nop
    ENDR
.line:
    ld a,8
    ldh [WX],a
    REPT 73 - 23 - (2+3)
        nop
    ENDR
    ld a,7
    ldh [WX],a
    REPT 114 - 73 + 23 - (1+3) - (2+3)
        nop
    ENDR
    dec b
    jr nz,.line
    ; The last iteration ends on LY 73. Leave an eight-line gap. Set WX=15 in
    ; HBlank of LY 80 for a fixed eight-pixel ruler on lines 81..95.
    REPT 7*114 + 56
        nop
    ENDR
    ld a,15
    ldh [WX],a
    REPT 15*114
        nop
    ENDR
    xor a
    ldh [$ff43],a
    ld a,$93
    ldh [LCDC],a
    reti
