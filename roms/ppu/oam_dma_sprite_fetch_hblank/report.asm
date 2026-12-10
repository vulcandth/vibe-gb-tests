SendReport:
IF DEF(HARDWARE_VERDICT)
    call ReportTitle
ELSE
    ld a,[wAgb]
    and a
    ld de,MeasureCgb
    jr z,.title
    ld de,MeasureAgb
ENDC
.title:
    ld a,[de]
    inc de
    and a
    jr z,.codes
    call SendByte
    jr .title
.codes:
    ld hl,wCodes
    ld b,GROUPS
.code:
    ld a,' '
    call SendByte
    ld a,[hli]
    call SendHex
    ld a,[hli]
    call SendHex
    dec b
    jr nz,.code
    ld a,' '
    call SendByte
    ld a,[wFault]
    call SendHex
    ld a,10
IF DEF(HARDWARE_VERDICT)
    jp SendByte
ELSE
    call SendByte
    ; Emit each raw point as index, SCAN, NEXT and TOP after the summary.
    ld hl,wCurves
    ld c,0
.point:
    ld a,c
    call SendHex
    push hl
    REPT GROUPS
        ld a,' '
        call SendByte
        ld a,[hl]
        call SendHex
        ld de,PHASES
        add hl,de
    ENDR
    pop hl
    inc hl
    ld a,10
    call SendByte
    inc c
    ld a,c
    cp PHASES
    jr nz,.point
    ret

MeasureCgb: db "MEASURE CGB",0
MeasureAgb: db "MEASURE GBA",0
ENDC

INCLUDE "lib/serial.asm"
