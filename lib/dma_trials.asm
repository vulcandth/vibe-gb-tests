; One timing sweep per case. The optional cart runs the same descriptors
; in order and retains each seven-byte report for the result screens.
DEF LCDC EQU $ff40
DEF STAT EQU $ff41
DEF LY   EQU $ff44
DEF LYC  EQU $ff45
DEF DMA  EQU $ff46
DEF MAP  EQU $9c00
DEF READS EQU 28
DEF CASES EQU 6
DEF SIZE EQU 1+CASES

SECTION "STAT interrupt", ROM0[$48]
    jp hl
SECTION "Entry", ROM0[$100]
    nop
    jp Start
    ds $150-@,0
SECTION "DMA trials", ROM0[$150]
Start:
    di
    ld sp,$fffe
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    ld hl,wDone
    ld b,wEnd-wDone
    call Fill
    call Blank
    call InitVideo
.measure:
    call SelectTest
    ld hl,MAP+8*32+2
    ld de,Running
    call Text
    call Enable
    xor a
    ld [wCase],a
.case:
    xor a
    ld [wSample],a
    ld [wCount],a
.sample:
    ld a,[wLine]
    ld [wTarget],a
    call Trial
    ; Count the leading mode 3 samples. Require a single transition to
    ; HBlank, with both modes present, before accepting the count.
    ld b,a
    ld a,[wSample]
    ld c,a
    ld a,b
    and a
    jr z,.blank
    cp 3
    jr nz,.bad
    ld a,[wCount]
    cp c
    jr nz,.bad
    inc a
    ld [wCount],a
    cp READS
    jr c,.next
    jr .bad
.blank:
    ld a,c
    and a
    jr nz,.next
.bad:
    call Result
    ld [hl],1
.next:
    ld hl,wSample
    inc [hl]
    ld a,[hl]
    cp READS
    jr c,.sample
    call Result
    inc hl
    ld a,[wCase]
    ld e,a
    ld d,0
    add hl,de
    ld a,[wCount]
    ld [hl],a
    ld hl,wCase
    inc [hl]
    ld a,[hl]
    cp CASES
    jr c,.case
    call Report
    call Blank
    ld hl,wPage
    inc [hl]
    ld a,[hl]
    cp PAGES
    jp c,.measure
    xor a
    ld [hl],a
.show:
    xor a
    ld [wSample],a
    call SelectTest
    call Draw
    call Enable
    ld a,$a5
    ld [wDone],a
.frame:
    ld hl,wLive
    call Indirect
IF PAGES > 1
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
    ld hl,wHeld
    ld a,[hl]
    ld [hl],b
    and a
    jr nz,.frame
    ld a,b
    and a
    jr z,.frame
    ld hl,wPage
    bit 0,b
    jr z,.left
    inc [hl]
    ld a,[hl]
    cp PAGES
    jr c,.change
    xor a
    ld [hl],a
    jr .change
.left:
    dec [hl]
    bit 7,[hl]
    jr z,.change
    ld [hl],PAGES-1
.change:
    call Blank
    xor a
    ld [wDone],a
    jr .show
ELSE
    jr .frame
ENDC

; Test descriptor = title, labels, setup, per-trial setup, live screen,
; sampled line, WY, and whether to wait for DMA before reading STAT.
SelectTest:
    ; Reset the unsigned sprite tiles in both banks on every page.
    ; The signed font starts at $8800.
    ld a,1
    ldh [$ff4f],a
    call ClearObjects
    xor a
    ldh [$ff4f],a
    call ClearObjects
    xor a
    ld hl,wOld
    ld b,160
    call Fill
    ld hl,wNew
    ld b,160
    call Fill
    ld a,[wPage]
    add a
    ld e,a
    ld d,0
    ld hl,Tests
    add hl,de
    ld a,[hli]
    ld d,[hl]
    ld e,a
    ld hl,wConfig
    ld b,wConfigEnd-wConfig
    call Copy
    ld a,[wWY]
    ldh [$ff4a],a
    ld de,Early
    ld a,[wLate]
    and a
    jr z,.copy
    ld de,Late
.copy:
    ld hl,$ff80
    ld b,EarlyEnd-Early
    call Copy
    ld hl,wInit
Indirect:
    ld a,[hli]
    ld h,[hl]
    ld l,a
    jp hl

; wTarget is the line to observe. Setup patches the FF46 destination,
; the launch delay, and the STAT delay before arming the LYC interrupt.
Trial:
    ld hl,wPrepare
    call Indirect
    ld a,HIGH(wOld)
    ldh [DMA],a
    REPT 165
        nop
    ENDR
    ld a,[wSkip]
    ld hl,wSample
    sub [hl]
    ldh [$ff80+EarlySkip-Early],a
    ld a,[wCase]
    and a
    ld a,LOW(DMA)
    jr nz,.arm
    ld a,$ef ; control writes to scratch HRAM
.arm:
    ldh [$ff83],a
    ld a,$40
    ldh [STAT],a
    xor a
    ldh [$ff0f],a
    ld a,2
    ldh [$ffff],a
    ld a,[wDelay]
    ld l,a
    ld h,HIGH(Launch)
    ei
    halt
    nop
    di
    and 3
    ld b,a
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    ld a,b
    ret

; Enter the NOP runway at Launch minus the number of delay M-cycles.
; With no NOPs, the store at FF82 finishes at dot 74 in the AGB trace.
SECTION "Launch", ROM0, ALIGN[8]
    ds 100,0
Launch:
    call $ff80
    reti

; A phase is expressed in dots. The first STAT read ends at target dot
; 234. The late path waits 644 dots between the delay and the read.
; On the early path the same wait follows the read to keep execution in HRAM.
MACRO phase
    ASSERT (\1 - 74) % 4 == 0 && \1 >= 74 && \1 <= 474
    DEF pause\@ EQU (\2 * 456 + 234 - \1 - 24 - (\2 != 0) * 644) / 4
    ASSERT pause\@ >= 0 && pause\@ + READS <= 75
    db LOW(Launch) - (\1 - 74) / 4, 74 - pause\@
ENDM

Phase:
    ld a,[wCase]
    add a
    ld e,a
    ld d,0
    add hl,de
    ld a,[hli]
    ld [wDelay],a
    ld a,[hl]
    ld [wSkip],a
    ret

MACRO wait_dma
    ld a,40
.loop\@:
    dec a
    jr nz,.loop\@
ENDM

MACRO transfer
\1:
    ld a,HIGH(wNew)
    ldh [DMA],a
    ; JR displacement must stay at the same address in both templates.
    db $18
\1Skip:
    db 0
    REPT 74
        nop
    ENDR
    IF \2
        wait_dma
    ENDC
    ldh a,[STAT]
    ld b,a
    IF !\2
        wait_dma
    ENDC
    ld a,b
    ret
\1End:
ENDM
    transfer Early,0
    transfer Late,1
ASSERT EarlyEnd-Early == LateEnd-Late
ASSERT EarlySkip-Early == LateSkip-Late
ASSERT EarlyEnd-Early < $6f

; Repeated trials are at least eight lines apart. Start setup six lines
; ahead of the target so the preload finishes before the interrupt.
RepeatTrial:
    ld [wTarget],a
    sub 6
    ld c,a
.wait:
    ldh a,[LY]
    cp c
    jr nz,.wait
    jp Trial

Blank:
    ldh a,[LY]
    cp 144
    jr nc,Blank
.wait:
    ldh a,[LY]
    cp 144
    jr nz,.wait
    xor a
    ldh [LCDC],a
    ret

Enable:
    ld a,[wWY]
    and a
    ld a,$e3
    jr z,.on
    ld a,$eb
.on:
    ldh [LCDC],a
    ret

Fill:
    ld [hli],a
    dec b
    jr nz,Fill
    ret

Copy:
    ld a,[de]
    ld [hli],a
    inc de
    dec b
    jr nz,Copy
    ret

InitVideo:
    xor a
    ldh [$ff42],a
    ldh [$ff43],a
    ld a,7
    ldh [$ff4b],a
    ld a,1
    ldh [$ff4f],a
    call Clear
    xor a
    ldh [$ff4f],a
    call Clear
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
ClearObjects:
    ld hl,$8000
    xor a
    REPT 8
        ld b,0
        call Fill
    ENDR
    ret

Clear:
    ld hl,$8000
.loop:
    xor a
    ld [hli],a
    ld a,h
    cp $a0
    jr nz,.loop
    ret

Result:
    ld hl,wResults
    ld de,SIZE
    ld a,[wPage]
.loop:
    and a
    ret z
    add hl,de
    dec a
    jr .loop

IF DEF(VERIFY_TRIAL)
ASSERT PAGES == 1
; Compare all six counts and the transition fault byte. A timing
; verdict alone cannot tell us which sprites reached the LCD.
CheckTiming:
    ld hl,wResults
    ld de,Expected
    ld b,SIZE
.loop:
    ld a,[de]
    cp [hl]
    ret nz
    inc de
    inc hl
    dec b
    jr nz,.loop
    ret

Report:
    call CheckTiming
    ld hl,PassLine
    jr z,.send
    ld hl,FailLine
.send:
    ld a,[hli]
    and a
    ret z
    call SendByte
    jr .send
ELSE
Report:
    ld hl,wTitle
    ld a,[hli]
    ld h,[hl]
    ld l,a
.label:
    ld a,[hli]
    and a
    jr z,.data
    call SendByte
    jr .label
.data:
    call Result
    ld b,SIZE
.send:
    ld a,' '
    call SendByte
    ld a,[hli]
    call SendHex
    dec b
    jr nz,.send
    ld a,10
    jp SendByte
ENDC

Draw:
    ; Use the same window map on every page. With WY=144, draw it as
    ; the background instead (LCDC bit 3). Clear the previous labels.
    ld hl,MAP
    ld bc,32*18
.clear:
    xor a
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.clear
    call Result
    ld a,[hli]
    push hl
IF !DEF(VERIFY_TRIAL)
    and a
    ld de,Error
    jr nz,.title
    ld a,[wTitle]
    ld e,a
    ld a,[wTitle+1]
    ld d,a
.title:
    ld hl,MAP+32+4
ELSE
    call CheckTiming
    ld de,PassTitle
    jr z,.verdict
    ld de,FailTitle
.verdict:
    ld hl,MAP+32+2
ENDC
    call Text
    ld a,[wLabels]
    ld e,a
    ld a,[wLabels+1]
    ld d,a
    pop bc
    FOR i, CASES
        ld hl,MAP+(4+2*i)*32+5
        call Text
        inc de
        ld hl,MAP+(4+2*i)*32+15
        ld a,[bc]
        inc bc
        call HexByte
    ENDR
    ret

IF DEF(VERIFY_TRIAL)
PassTitle: db "TIME PASS",0
FailTitle: db "TIME FAIL",0
ENDC
Running: db "RUN",0
Error: db "ERROR",0
INCLUDE "lib/text.asm"
INCLUDE "lib/serial.asm"
Font: INCBIN "build/font.bin"
FontEnd:

SECTION "Reports", WRAM0[$c200]
wDone: ds 1
wResults: ds PAGES*SIZE
wPage: ds 1
wHeld: ds 1
wSample: ds 1
wCount: ds 1
wCase: ds 1
wTarget: ds 1
wDelay: ds 1
wSkip: ds 1
wConfig:
wTitle: ds 2
wLabels: ds 2
wInit: ds 2
wPrepare: ds 2
wLive: ds 2
wLine: ds 1
wWY: ds 1
wLate: ds 1
wConfigEnd:
wEnd:
ASSERT wEnd-wDone <= 255
SECTION "Source", WRAM0[$c300]
wNew: ds 160
SECTION "Preload", WRAM0[$c400]
wOld: ds 160
