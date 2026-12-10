IF DEF(HARDWARE_VERDICT)
; Z means both measured row fingerprints, controls and fault flag agree
; with the photographed summaries on retail CGB B/C/D and GBA.
TimingMatches:
    ld hl,wFault
    ld a,[hli]
    and a
    ret nz
    ld a,[hli]
    cp $08
    ret nz
    ld a,[hl]
    cp $1c
    ret nz
    ld hl,wCodes
    ld b,4
.byte:
    ld a,[hli]
    cp $4a
    ret nz
    dec b
    jr nz,.byte
    ret
ENDC

Report:
IF DEF(HARDWARE_VERDICT)
    call TimingMatches
    ld de,FailPrefix
    jr nz,.prefix
    ld de,PassPrefix
.prefix:
    ld a,[de]
    inc de
    and a
    jr z,.family
    call SendByte
    jr .prefix
.family:
ENDC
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
IF !DEF(HARDWARE_VERDICT)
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
ENDC
    ret
Space:
    ld a,' '
    jp SendByte
NewLine:
    ld a,10
    jp SendByte
IF DEF(HARDWARE_VERDICT)
PassPrefix: db "PASS TIME ",0
FailPrefix: db "FAIL TIME ",0
CgbReport: db "CGB",0
AgbReport: db "GBA",0
ELSE
CgbReport: db "EDGE 01 CGB",0
AgbReport: db "EDGE 01 GBA",0
ENDC
INCLUDE "lib/serial.asm"
