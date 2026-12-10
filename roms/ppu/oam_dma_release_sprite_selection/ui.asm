VBlank:
    ldh a,[LY]
    cp 144
    jr nc,VBlank
.wait:
    ldh a,[LY]
    cp 144
    jr nz,.wait
    ret

InitVideo:
    ld a,1
    ldh [$ff4f],a
    call ClearMap
    xor a
    ldh [$ff4f],a
    call ClearMap
    ; Mirror the font into the signed tile addressing region for
    ; Gold's LCDC=$E3 during acquisition; the summary uses LCDC=$91.
    ld hl,$8000
    call LoadFont
    ld hl,$9000
    call LoadFont
    ld hl,$8f00
    ld b,16
.ink:
    ld a,$ff
    ld [hli],a
    dec b
    jr nz,.ink
    ld a,$80
    ldh [$ff68],a
    ldh [$ff6a],a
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
    ret
LoadFont:
    ld de,Font
    ld bc,FontEnd-Font
.copy:
    ld a,[de]
    ld [hli],a
    inc de
    ld a,h
    cp $98
    jr nz,.advance
    ld h,$88
.advance:
    dec bc
    ld a,b
    or c
    jr nz,.copy
    ret

ClearMap:
    ld hl,MAP
    ld bc,1024
.clear:
    xor a
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.clear
    ret

; Serial and detail pages use the same order: scene, tail, slot, target.
IF DEF(SLOT_VERIFIER)
; Retail evidence covers the displayed Y and checksum of each scene.
; A calibration fault invalidates all three. The individual masks and
; strobe indices have no independently measured acceptance values.
Verdict:
    ld a,[wFault]
    and a
    jr nz,.fail
    ld hl,wMasks
    ld a,CASES
.next:
    push af
    push hl
    inc hl
    inc hl
    bit 2,[hl] ; hidden target must have reached HBlank
    jr nz,.badCenter
    inc hl
    bit 2,[hl] ; placed target must still be in mode 3
    jr z,.badCenter
    pop hl
    ld b,12
    call CRC16
    ld a,d
    cp $4f
    jr nz,.badCode
    ld a,e
    cp $49
    jr nz,.badCode
    pop af
    dec a
    jr nz,.next
    ld de,PassText
    ret
.badCenter:
    pop hl
.badCode:
    pop af
.fail:
    ld de,FailText
    ret

Report:
    call Verdict
.send:
    ld a,[de]
    inc de
    and a
    jr z,.end
    call SendByte
    jr .send
.end:
    ld a,10
    jp SendByte
PassText: db "PASS SLOT",0
FailText: db "FAIL SLOT",0
ELSE
Report:
    ld hl,SerialLabel
.label:
    ld a,[hli]
    and a
    jr z,.data
    call SendByte
    jr .label
.data:
    ld a,[wFault]
    call SendHex
    ld b,3
    ld hl,wCal
    call SendGroup
    ld c,6
.group:
    ld a,10
    call SendByte
    ld b,6
    call SendGroup
    dec c
    jr nz,.group
    ld a,10
    jp SendByte
SendGroup:
    ld a,' '
    call SendByte
    ld a,[hli]
    call SendHex
    dec b
    jr nz,SendGroup
    ret

ENDC

Draw:
    call VBlank
    xor a
    ldh [LCDC],a
    call ClearMap
IF DEF(SLOT_VERIFIER)
    call Verdict
    ld hl,MAP+32+1
ELSE
    ld a,[wPage]
    and a
    jr nz,.detail
    ld hl,MAP+32+1
    ld de,Title
ENDC
    call Text
    ld a,[wFault]
    and a
    jr z,.codes
    ld hl,MAP+4*32+1
    ld de,Check
    call Text
.codes:
    ld de,wMasks
    ld hl,MAP+6*32+1
    ld c,3
.code:
    push bc
    push hl
    push de
    ld a,'D'
    sub c
    call Glyph
    ld a,' '
    call Glyph
    ; Zero-tail, center slot, center phase. A hidden-target response
    ; makes this control ambiguous even if the placed target responds.
    push de
    ld a,[wFault]
    and a
    ld a,'X'
    jr nz,.indicator
    inc de
    inc de
    ld a,[de]
    bit 2,a
    ld a,'X'
    jr nz,.indicator
    inc de
    ld a,[de]
    bit 2,a
    ld a,'N'
    jr z,.indicator
    ld a,'Y'
.indicator:
    call Glyph
    ld a,' '
    call Glyph
    pop de
    push hl
    ld h,d
    ld l,e
    ld b,12
    call CRC16
    pop hl
    ld a,d
    call HexByte
    ld a,e
    call HexByte
    pop hl
    ld de,12
    add hl,de
    ld d,h
    ld e,l
    pop hl
    ld bc,4*32
    add hl,bc
    pop bc
    dec c
    jr nz,.code
    jr .on
.detail:
    ; Each page shows the hidden/placed bitmasks for three successive slots.
    dec a
    ld c,a
    srl a
    add 'A'
    ld hl,MAP+32+1
    call Glyph
    ld a,' '
    call Glyph
    ld de,Tail
    call Text
    ld a,c
    and 1
    add '0'
    call Glyph
    ld a,c
    add a
    add c
    add a
    add LOW(wMasks)
    ld e,a
    ld d,HIGH(wMasks)
    ld hl,MAP+6*32+1
    ld c,3
.row:
    ; B(efore), A(t), N(ext) are the three independently tested slots.
    ld a,c
    cp 3
    ld a,'B'
    jr z,.word
    ld a,c
    cp 2
    ld a,'A'
    jr z,.word
    ld a,'N'
.word:
    push hl
    call Glyph
    ld a,' '
    call Glyph
    ld a,[de]
    inc de
    call HexByte
    ld a,' '
    call Glyph
    ld a,[de]
    inc de
    call HexByte
    pop hl
    push bc
    ld bc,4*32
    add hl,bc
    pop bc
    dec c
    jr nz,.row
.on:
    ld a,$91
    ldh [LCDC],a
    ret

SerialLabel: db "SLOT 01 ",0
Title: db "SLOT 01",0
Check: db "CHECK",0
Running: db "RUNNING",0
Tail: db "TAIL ",0
Font: INCBIN "build/font.bin"
FontEnd:
