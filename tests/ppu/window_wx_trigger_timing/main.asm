DEF LCDC EQU $ff40
DEF STAT EQU $ff41
DEF LY EQU $ff44
DEF WX EQU $ff4b
DEF BG EQU $9800
DEF WIN EQU $9c00
DEF SAMPLES EQU 4

SECTION "VBlank", ROM0[$40]
    jp Probe
SECTION "Entry", ROM0[$100]
    nop
    jp Start
    ds $150-@,0
SECTION "WX experiment", ROM0[$150]
Start:
    di
    cp $11 ; Match the enhanced header of the source trace. Only run in CGB mode.
.unsupported:
    jr nz,.unsupported
    ld sp,$fffe
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    call LcdOff
    call InitVideo
    ld hl,BG+13*32+1
    ld de,Busy
    call Text
    xor a
    ld [wReady],a
    ld [wCase],a
    ld [wSample],a
    ld [wHeld],a
    ld [wEdge],a
    call LcdOn
    ; Each sample gets a fresh frame. Nothing draws the marker until all
    ; samples have been taken, so the automatic sweep cannot flash the blocks.
.collect:
    call Trial
    ld a,[wCase]
    add a
    add a
    ld hl,wSample
    add [hl]
    ld e,a
    ld d,0
    inc [hl]
    ld hl,wModes
    add hl,de
    ld a,[wMode]
    ld [hl],a
    ld a,[wSample]
    cp SAMPLES
    jr c,.collect
    xor a
    ld [wSample],a
    ld hl,wCase
    inc [hl]
    ld a,[hl]
    cp CASES
    jr c,.collect

    call LcdOff
    call Report
    xor a
    ld [wCase],a
    call Draw
    call LcdOn
    ld a,$a5
    ld [wReady],a
.show:
    call Trial
    call Keys
    jr z,.show
    call LcdOff
    call Draw
    call LcdOn
    jr .show

; Case table contains old WX, new WX and the nominal write M-cycle.
; Put the trace first, then the two independent marker controls.
Cases:
    db 8,7,23
    db 8,8,23
    db 167,167,23
    db 8,7,21
    db 8,7,22
    db 8,7,24
    db 8,7,25
    FOR t,21,26
        db 9,7,t
    ENDR
ReverseCases:
    FOR t,21,26
        db 7,8,t
    ENDR
IF DEF(WX_VERIFIER)
DEF CASES EQU 3
ELSE
DEF CASES EQU (@-Cases)/3
ENDC
DEF EDGE_CASE EQU (ReverseCases-Cases)/3+2

CasePtr:
    ld a,[wCase]
    ld e,a
    add a
    add e
    ld e,a
    ld d,0
    ld hl,Cases
    add hl,de
    ret

INCLUDE "tests/ppu/window_wx_trigger_timing/timing.asm"
INCLUDE "tests/ppu/window_wx_trigger_timing/display.asm"
INCLUDE "lib/text.asm"
INCLUDE "lib/serial.asm"

IF DEF(WX_VERIFIER)
INCLUDE "tests/ppu/window_wx_trigger_timing/verdict.asm"
ELSE
Report:
    ld hl,Header
    call SendString
    xor a
    ld [wCase],a
    ld bc,wModes
.row:
    ld a,[wCase]
    call SendHex
    call CasePtr
    ld d,3
.field:
    ld a,' '
    call SendByte
    ld a,[hli]
    call SendHex
    dec d
    jr nz,.field
    ld a,' '
    call SendByte
    ld d,SAMPLES
.mode:
    ld a,[bc]
    inc bc
    add '0'
    call SendByte
    dec d
    jr nz,.mode
    ld a,10
    call SendByte
    ld hl,wCase
    inc [hl]
    ld a,[hl]
    cp CASES
    jr c,.row
    ld hl,Footer
ENDC
SendString:
    ld a,[hli]
    and a
    ret z
    call SendByte
    jr SendString
Header:
    db "WX01",10,0
Footer:
    db "END",10,0
Busy:
    db "WAIT",0

SECTION "Raw report", WRAM0[$c200]
wReady: ds 1
wModes: ds CASES*SAMPLES
ASSERT HIGH(wModes) == HIGH(@-1) ; Draw indexes this array within a page
wCase: ds 1
wSample: ds 1
wMode: ds 1
wHeld: ds 1
wEdge: ds 1
IF DEF(WX_VERIFIER)
wFailed: ds 1
ENDC
