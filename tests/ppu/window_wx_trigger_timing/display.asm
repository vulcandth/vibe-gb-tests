LcdOff:
    ldh a,[LY]
    cp 144
    jr nz,LcdOff
    xor a
    ldh [LCDC],a
    ret

LcdOn:
    ld a,1
    ldh [$ffff],a
    ld a,$93
    ldh [LCDC],a
    ret

InitVideo:
    xor a
    ldh [$ff42],a
    ldh [$ff4a],a
    ld hl,$fe00
    ld b,160
.oam:
    ld [hli],a
    dec b
    jr nz,.oam
    ld a,1
    ldh [$ff4f],a
    ld hl,BG
    call Clear
    xor a
    ldh [$ff4f],a
    ld hl,$8000
    call Clear
    ld a,$80
    ldh [$ff68],a
    ld a,$ff
    ldh [$ff69],a
    ld a,$7f
    ldh [$ff69],a
    xor a
    REPT 6
        ldh [$ff69],a
    ENDR
    ld hl,$8000
    ld de,Font
    ld bc,FontEnd-Font
.copy:
    ld a,[de]
    inc de
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.copy
    ret

Clear:
    xor a
    ld [hli],a
    ld a,h
    cp $a0
    jr nz,Clear
    ret

PaintBlocks:
    ; Clear the alternate view before restoring the parity marker.
    ld hl,BG+32
    xor a
    call FillRows
    ; Unsigned tiles 1 and 2 are part of the space glyph, keeping the
    ; untimed first frame after LCD enable blank above the caption.
    ; BG is black on line 9 only. The window covers it with white.
    ld hl,$9022
    ld a,$ff
    ld [hli],a
    ld [hl],a
    ld hl,BG+32
    ld b,32
    ld a,2
    call Fill
    ; Tile 7E is black on even rows in unsigned mode, odd in signed
    ; mode. Tile 7F is the inverse. Both forms of tile zero are blank.
    ld hl,$87e0
    ld a,$ff
    call Stripes
    xor a
    call Stripes
    ld hl,$97e0
    xor a
    call Stripes
    ld a,$ff
    call Stripes
    FOR y,3,11
        ld hl,WIN+y*32+1
        ld b,8
        ld a,$7e
        call Fill
        ld hl,WIN+y*32+11
        ld b,8
        ld a,$7f
        call Fill
    ENDR
    ret
Fill:
    ld [hli],a
    dec b
    jr nz,Fill
    ret
Stripes:
    ld b,8
.row:
    ld [hli],a
    ld [hli],a
    cpl
    dec b
    jr nz,.row
    ret

; Fill tile rows 1..11. B=0 gives the first 256 bytes.
FillRows:
    ld b,0
    call Fill
    ld b,96
    jp Fill

PaintEdge:
    ld hl,$9010
    ld b,16
    ld a,$ff
    call Fill
    ld hl,BG+32
    ld a,1
    call FillRows
    ld hl,WIN+32
    xor a
    jp FillRows

; LCD is off while writing the two 16-pixel lines.
Draw:
    ld a,[wEdge]
    and a
    jr z,.blocks
    call PaintEdge
    ld hl,BG+13*32+1
    ld de,EdgeTitle
    call Text
    jr .params
.blocks:
    call PaintBlocks
    ld hl,BG+13*32+1
    ld de,Title
    call Text
    ld a,[wCase]
    call HexByte
    inc hl
    inc hl
    ld a,[wCase]
    add a
    add a
    add LOW(wModes)
    ld e,a
    ld d,HIGH(wModes)
    ld b,SAMPLES
.mode:
    ld a,[de]
    inc de
    call Nibble
    dec b
    jr nz,.mode
.params:
IF DEF(WX_VERIFIER)
    ld hl,BG+16*32+1
    ld de,PassCaption
    ld a,[wFailed]
    and a
    jp z,Text
    ld de,FailCaption
    jp Text
ELSE
    call CasePtr
    ld d,h
    ld e,l
    ld hl,BG+16*32+1
    ld a,[de]
    call HexByte
    inc de
    inc hl
    inc hl
    ld a,[de]
    call HexByte
    inc de
    inc hl
    inc hl
    ld a,'T'
    call Glyph
    ld a,[de]
    jp HexByte
ENDC
Title:
    db "WX",0
EdgeTitle:
    db "EDGE  0E ",0

; Right/left step, Up returns to the trace, Down repeats case 0E. One event per press.
Keys:
    ld a,$20
    ldh [$ff00],a
    REPT 4
        ldh a,[$ff00]
    ENDR
    cpl
    and 15
    ld b,a
    ld a,$30
    ldh [$ff00],a
    ld a,[wHeld]
    cpl
    and b
    ld hl,wHeld
    ld [hl],b
    ret z
    ld hl,wCase
    ld c,a
    xor a
    ld [wEdge],a
    bit 3,c
    jr z,.normal
    inc a
    ld [wEdge],a
    ld [hl],EDGE_CASE
    ret
.normal:
IF DEF(WX_VERIFIER)
    ; Down selects the reverse trial outside the three timed pages.
    ; Any other direction returns to the first page from this view.
    ld a,[hl]
    cp EDGE_CASE
    jr z,.first
ENDC
    bit 2,c
    jr nz,.first
    bit 1,c
    jr nz,.left
    inc [hl]
    ld a,[hl]
    cp CASES
    jr c,.changed
.first:
    ld [hl],0
    jr .changed
.left:
    ld a,[hl]
    and a
    jr nz,.previous
    ld [hl],CASES
.previous:
    dec [hl]
.changed:
    or 1
    ret

; Two MBC3000 readbacks zeroed $2000..$203F. Leave that range
; unused so a damaged glyph cannot obscure a hardware observation.
SECTION "WX font", ROM0[$2100]
Font:
    INCBIN "build/font.bin"
FontEnd:
