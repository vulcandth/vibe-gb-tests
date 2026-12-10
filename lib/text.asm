; Print a zero-terminated string at tile HL. Each cell is 16x16 pixels.
Text:
    ld a,[de]
    and a
    ret z
    inc de
    call Glyph
    jr Text

Glyph:
    push de
    push bc
    cp ' '
    jr z,.space
    sub '0'-1
    cp 11
    jr c,.index
    sub 'A'-'9'-1
    jr .index
.space:
    xor a
.index:
    add a
    add a
    ld [hli],a
    inc a
    ld [hli],a
    push hl
    ld bc,30
    add hl,bc
    inc a
    ld [hli],a
    inc a
    ld [hl],a
    pop hl
    pop bc
    pop de
    ret

HexByte:
    push af
    swap a
    call Nibble
    pop af
Nibble:
    and $0f
    add '0'
    cp '9'+1
    jr c,.print
    add 'A'-'9'-1
.print:
    jp Glyph
