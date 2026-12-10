SECTION "Display", ROM0
DEF MAP EQU $9800

InitDisplay:
    ; Explicitly set every attribute and visible map entry on a cold boot.
    ld a,1
    ldh [$ff4f],a
    call ClearMap
    xor a
    ldh [$ff4f],a
    call ClearMap
    ld hl,Font
    ld de,$8000
    ld bc,FontEnd-Font
.copy:
    ld a,[hli]
    ld [de],a
    inc de
    dec bc
    ld a,b
    or c
    jr nz,.copy
    ; Background index 0 is white, index 1 black. White OBJ palettes keep
    ; temporary sprite patterns unobtrusive while measurements run.
    ld a,$80
    ldh [$ff68],a
    ldh [$ff6a],a
    ld b,32
.palette:
    ld a,$ff
    ldh [$ff6b],a
    ld a,$7f
    ldh [$ff6b],a
    dec b
    jr nz,.palette
    ld a,$ff
    ldh [$ff69],a
    ld a,$7f
    ldh [$ff69],a
    xor a
    ldh [$ff69],a
    ldh [$ff69],a
    ld hl,MAP + 7*32 + 3
    ld de,Measuring
    jp Text

ClearMap:
    ld hl,MAP
    ld bc,1024
.loop:
    xor a
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.loop
    ret

INCLUDE "lib/text.asm"

INCLUDE "lib/crc16.asm"

Finish:
    ; Controls must distinguish an empty scan from a loaded sprite scan.
    ld hl,wControls
    ld a,[hli]
    cp [hl]
    jr c,.checksDone
    ld a,2
    ld [wFault],a
.checksDone:
    ld hl,wCurves
    ld bc,wCodes
    REPT GROUPS
        push bc
        ld b,PHASES
        call CRC16
        pop bc
        ld a,d
        ld [bc],a
        inc bc
        ld a,e
        ld [bc],a
        inc bc
    ENDR
IF DEF(HARDWARE_VERDICT)
    call CheckVerdict
ENDC
    call SendReport
    call DrawPage
    ld a,$a5
    ld [wDone],a
IF DEF(HARDWARE_VERDICT)
    ret
ELSE
; A frozen report is the default. Right/left reveal the raw trials;
; the B button returns to the signatures. No data ever goes to the cart.
.keys:
    call WaitVBlank
    ld a,$20
    ldh [$ff00],a
    call ReadPad
    and 3
    ld b,a
    ld a,$10
    ldh [$ff00],a
    call ReadPad
    and 2
    add a
    or b
    ld b,a
    ld a,$30
    ldh [$ff00],a
    ld a,[wKeys]
    cpl
    and b
    ld c,a
    ld a,b
    ld [wKeys],a
    ld a,c
    and a
    jr z,.keys
    ld hl,wPage
    bit 2,c
    jr z,.direction
    ld [hl],0
    jr .draw
.direction:
    bit 0,c
    jr z,.left
    inc [hl]
    ld a,[hl]
    cp PHASES+1
    jr c,.draw
    ld [hl],0
    jr .draw
.left:
    ld a,[hl]
    and a
    jr nz,.decrement
    ld [hl],PHASES+1
.decrement:
    dec [hl]
.draw:
    call DrawPage
    jr .keys

ReadPad:
    ldh a,[$ff00]
    ldh a,[$ff00]
    ldh a,[$ff00]
    cpl
    ret

ENDC

DrawPage:
    call WaitVBlank
    xor a
    ldh [rLCDC],a
    call ClearMap
    ld hl,MAP+1*32+1
    ld a,[wFault]
    and a
    jr z,.valid
IF DEF(HARDWARE_VERDICT)
    call ReportTitle
ELSE
    ld de,Check
ENDC
    call Text
    ld hl,MAP+5*32+1
    ld de,Fault
    call Text
    ld a,[wFault]
    call HexByte
    ld hl,MAP+9*32+1
    ld de,EmptyLabel
    call Text
    ld a,[wControls]
    call HexByte
    ld hl,MAP+13*32+1
    ld de,FullLabel
    call Text
    ld a,[wControls+1]
    call HexByte
    jp .on
.valid:
    ld a,[wPage]
    and a
    jr nz,.rawTitle
IF DEF(HARDWARE_VERDICT)
    call ReportTitle
ELSE
    ld de,Title
ENDC
    call Text
    jr .labels
.rawTitle:
    ld de,Point
    call Text
    ld a,[wPage]
    dec a
    call HexByte
.labels:
    ld hl,MAP+5*32+1
    ld de,ScanLabel
    call Text
    ld hl,MAP+9*32+1
    ld de,NextLabel
    call Text
    ld hl,MAP+13*32+1
    ld de,TopLabel
    call Text
    ld hl,MAP+5*32+11
    ld a,[wPage]
    and a
    jr nz,.raw
    ld de,wCodes
    ld b,GROUPS
.crc:
    push hl
    ld a,[de]
    inc de
    call HexByte
    ld a,[de]
    inc de
    call HexByte
    pop hl
    ld a,4*32
    add l
    ld l,a
    jr nc,.samePage
    inc h
.samePage:
    dec b
    jr nz,.crc
    jr .on
.raw:
    dec a
    ld c,a
    ld b,0
    ld de,wCurves
    push hl
    ld h,d
    ld l,e
    add hl,bc
    pop de
    REPT GROUPS
        ld a,[hl]
        push hl
        ld h,d
        ld l,e
        call HexByte
        ld hl,4*32
        add hl,de
        ld d,h
        ld e,l
        pop hl
        ld bc,PHASES
        add hl,bc
    ENDR
.on:
    ld a,$91
    ldh [rLCDC],a
    ret

Title: db "MEASURE",0
Measuring: db "RUNNING",0
Point: db "POINT ",0
Check: db "CHECK",0
Fault: db "FLAG ",0
EmptyLabel: db "EMPTY ",0
FullLabel: db "FULL ",0
ScanLabel: db "SCAN",0
NextLabel: db "NEXT",0
TopLabel: db "TOP",0

Font: INCBIN "build/font.bin"
FontEnd:

IF DEF(HARDWARE_VERDICT)
INCLUDE "experiments/ppu/oam_dma_sprite_fetch_hblank/verdict.asm"
ENDC
INCLUDE "experiments/ppu/oam_dma_sprite_fetch_hblank/report.asm"
