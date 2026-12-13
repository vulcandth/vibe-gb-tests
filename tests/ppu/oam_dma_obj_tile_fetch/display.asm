VBlank:
    ldh a,[LY]
    cp 144
    jr nc,VBlank
.wait:
    ldh a,[LY]
    cp 144
    jr nz,.wait
    ret

Copy:
    ld a,[de]
    ld [hli],a
    inc de
    dec b
    jr nz,Copy
    ret

InitVideo:
    ld a,1
    ldh [$ff4f],a
    call ClearVram
    call Markers
    xor a
    ldh [$ff4f],a
    call ClearVram
    call Markers
    ld hl,$9000
    ld de,Font
    ld bc,FontEnd-Font
.font:
    ld a,[de]
    ld [hli],a
    inc de
    ld a,h
    cp $98
    jr nz,.next
    ld h,$88
.next:
    dec bc
    ld a,b
    or c
    jr nz,.font
    ld a,$80
    ldh [$ff68],a
    ldh [$ff6a],a
    ld b,8
.palette:
    ld a,$ff
    ldh [$ff69],a
    ldh [$ff6b],a
    ld a,$7f
    ldh [$ff69],a
    ldh [$ff6b],a
    xor a
    REPT 6
        ldh [$ff69],a
        ldh [$ff6b],a
    ENDR
    dec b
    jr nz,.palette
    ret

ClearVram:
    ld hl,$8000
.loop:
    xor a
    ld [hli],a
    ld a,h
    cp $a0
    jr nz,.loop
    ret

Markers:
IF DEF(SOURCE_PROBE)
    jp SourceMarkers
ELSE
    ; Patterns read the same with X flip. The X bytes $48 and $50
    ; become Y-flipped attributes if the fetch sees a position word.
    ; Mark row 2 (7 - 5) for the early position words, and row 5 for
    ; the selected sprites and competing tile words. Leave row 2 of
    ; tile 68 blank because layout A uses it as a regular sprite.
    FOR tile, 0, 128
        IF tile == 0 || tile == 60 || tile == 76 || tile == 84
            ld a,%01100110
            ld [$8000+16*tile+4],a
        ENDC
        IF tile == 32 || tile == 33 || tile == 68 || tile == 69
            ld a,%01111110
            ld [$8000+16*tile+10],a
        ELIF (tile >= 4 && tile <= 7) || (tile >= 12 && tile <= 15) || (tile >= 60 && tile <= 63)
            ld a,%00111100
            ld [$8000+16*tile+10],a
        ENDC
    ENDR
    ret
ENDC

Draw:
    ld hl,MAP+7*32+3
    ld de,Spaces
    call Text
IF DEF(SOURCE_PROBE)
    call MaskSetupLines
ENDC
    ld hl,MAP
IF DEF(BUS_VERIFIER)
    call CheckTiming
    ld hl,MAP+1
    ld de,Title
ELSE
    ld de,Title
    ld a,[wFault]
    and a
ENDC
    jr z,.ok
    ld de,Error
.ok:
    call Text
    ld de,Labels
    FOR i, 6
        ld hl,MAP+(2+2*i)*32+11
        call Text
        inc de
    ENDR
    ld hl,MAP+15*32+11
    ld de,Game
    call Text
    jp Header

Keys:
    ld a,$20
    ldh [$ff00],a
    REPT 4
        ldh a,[$ff00]
    ENDR
    cpl
    and 3
    ld b,a
    ld a,$30
    ldh [$ff00],a
    ld a,b
    and a
    ret z
    and 1
    ld hl,wPage
    cp [hl]
    ret z
    ld [hl],a
Header:
IF DEF(BUS_VERIFIER)
    ld hl,MAP+15*32
    ld a,[wPage]
    add 'A'
    jp Glyph

Title: db "TIME PASS",0
Error: db "TIME FAIL",0
ELSE
    ld hl,MAP+8
    ld a,[wPage]
    add 'A'
    call Glyph
    ld a,[wPage]
    add a
    ld e,a
    ld d,0
    ld hl,wCounts
    add hl,de
    ld a,[hli]
    ld b,[hl]
    ld hl,MAP+12
    call HexByte
    ld a,b
    jp HexByte

IF DEF(TAG_PROBE)
Title: db "TAG",0
ELIF DEF(SOURCE_PROBE)
Title: db "MAP",0
ELSE
Title: db "BUS",0
ENDC
Error: db "ERR",0
ENDC
IF DEF(SOURCE_PROBE)
Busy: db "RUN",0
ELSE
Busy: db "WAIT",0
ENDC
Spaces: db "    ",0
Labels: db "CTRL",0,"118",0,"122",0,"126",0,"130",0,"134",0
Game: db "GAME",0

SECTION "OBJ fetch font", ROM0[$2100]
Font:
IF DEF(SOURCE_PROBE)
    ; Only use glyphs through U, so signed BG tiles stay in $9000..$97ff.
    ; The usual extended alphabet would overwrite OBJ tiles $80..$93.
    INCBIN "build/font.bin",0,128*16
ELSE
    INCBIN "build/font.bin"
ENDC
FontEnd:
