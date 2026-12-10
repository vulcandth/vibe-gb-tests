; Executed only after all timing measurements and CRCs have finished.
CheckVerdict:
    ld a,[wFault]
    and a
    jr nz,.store
    ld de,CgbCodes
    ld a,[wAgb]
    and a
    jr z,.compare
    ld de,AgbCodes
.compare:
    ld hl,wCodes
    ld b,GROUPS * 2
.byte:
    ld a,[de]
    inc de
    sub [hl]
    jr nz,.store
    inc hl
    dec b
    jr nz,.byte
.store:
    ld [wFailed],a ; Zero only for valid controls and a matching profile.
    ret

CgbCodes: db $07,$c8,$3c,$53,$56,$59
AgbCodes: db $07,$c8,$aa,$c4,$56,$59

; One title supplies both the LCD and the serial verdict.
ReportTitle:
    push hl
    ld a,[wAgb]
    and a
    ld de,PassCgb
    ld hl,FailCgb
    jr z,.verdict
    ld de,PassAgb
    ld hl,FailAgb
.verdict:
    ld a,[wFailed]
    and a
    jr z,.done
    ld d,h
    ld e,l
.done:
    pop hl
    ret

PassCgb: db "PASS CGB",0
FailCgb: db "FAIL CGB",0
PassAgb: db "PASS GBA",0
FailAgb: db "FAIL GBA",0

SendReport:
    call ReportTitle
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
    jr SendByte

INCLUDE "lib/serial.asm"

