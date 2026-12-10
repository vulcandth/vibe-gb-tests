Report:
    ld de,CgbReport
    ld a,[wAgb]
    and a
    jr z,.title
    ld de,AgbReport
.title:
    ld a,[de]
    inc de
    and a
    jr z,.summary
    call SendByte
    jr .title
.summary:
    ld hl,wCodes
    ld b,2
.code:
    call Space
    ld a,[hli]
    call SendHex
    ld a,[hli]
    call SendHex
    dec b
    jr nz,.code
    call Space
    ld a,[wControls]
    call SendHex
    ld a,[wControls+1]
    call SendHex
    call Space
    ld a,[wFault]
    call SendHex
    call NewLine
    ld hl,wCurves
    ld c,0
.point:
    ld a,c
    call SendHex
    call Space
    ld a,[hl]
    call SendHex
    call Space
    push hl
    ld de,N
    add hl,de
    ld a,[hl]
    pop hl
    call SendHex
    inc hl
    call NewLine
    inc c
    ld a,c
    cp N
    jr c,.point
    ret
Space:
    ld a,' '
    jp SendByte
NewLine:
    ld a,10
    jp SendByte
CgbReport: db "EDGE 01 CGB",0
AgbReport: db "EDGE 01 GBA",0
INCLUDE "lib/serial.asm"
