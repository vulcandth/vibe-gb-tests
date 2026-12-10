DEF LY EQU $ff44
DEF LYC EQU $ff45
DEF STAT EQU $ff41
DEF LCDC EQU $ff40
DEF DMA EQU $ff46
DEF MAP EQU $9800
DEF N EQU 16
DEF READS EQU 12
DEF SOLID EQU $a0
DEF BLANK EQU $a1

SECTION "STAT vector", ROM0[$48]
    jp hl
SECTION "Header", ROM0[$100]
    nop
    jp Start
    ds $150-@,0
SECTION "Main", ROM0[$150]
Start:
    di
    ld sp,$fffe
    ld a,b
    and 1
    ld [wAgb],a
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    call VBlank
    xor a
    ldh [LCDC],a
    ldh [$ff42],a
    ldh [$ff43],a
    ldh [$ff4a],a
    ldh [$ff4b],a
    ld hl,wResults
    ld b,wEnd-wResults
.zero:
    ld [hli],a
    dec b
    jr nz,.zero
    call InitDisplay
    call SeedPages
    ld hl,MAP+7*32+3
    ld de,Running
    call Text
    ld a,$93
    ldh [LCDC],a
    ; Two no-DMA controls followed by one sweep on each target line.
    ld hl,wControls
    ld b,2
.controls:
    push bc
    push hl
    call Measure
    pop hl
    ld [hli],a
    ld a,1
    ld [wGroup],a
    pop bc
    dec b
    jr nz,.controls
    ld hl,wCurves
    ld a,2
.group:
    ld [wGroup],a
    xor a
    ld [wPhase],a
.point:
    push hl
    call Measure
    pop hl
    ld [hli],a
    ld a,[wPhase]
    inc a
    ld [wPhase],a
    cp N
    jr c,.point
    ld a,[wGroup]
    inc a
    cp 4
    jr c,.group
    ld hl,wControls
    ld a,[hli]
    cp [hl]
    jr c,.valid
    ld a,2
    ld [wFault],a
.valid:
    ld hl,wCurves
    ld b,N
    call CRC16
    ld a,d
    ld [wCodes],a
    ld a,e
    ld [wCodes+1],a
    ld b,N
    call CRC16
    ld a,d
    ld [wCodes+2],a
    ld a,e
    ld [wCodes+3],a
    call Report
IF DEF(HARDWARE_VERDICT)
    ; Keep drawing the actual DMA trial. The CPU can verify STAT timing,
    ; while a person or a framebuffer comparator verifies the pixels.
    ld a,3
    ld [wPage],a
ENDC
    ld a,8
    ld [wPhase],a
    call Draw
    ld a,$a5
    ld [wDone],a
.loop:
    call VBlank
IF DEF(HARDWARE_VERDICT)
    call WordFrame
    jr .loop
ELSE
    call Keys
    ld a,[wPage]
    and a
    jr z,.loop
    cp 3
    jr nc,.word
    call EdgeSetup
    call EdgeTrial
    ; Restore before line 143 while preserving both observed rows. The edge
    ; trial repeats every frame, even without a button press.
.wait16:
    ldh a,[LY]
    cp 16
    jr nz,.wait16
    call RestoreOld
    jr .loop
.word:
    call WordFrame
    jr .loop
ENDC

VBlank:
    ldh a,[LY]
    cp 144
    jr nc,VBlank
.wait:
    ldh a,[LY]
    cp 144
    jr nz,.wait
    ret

SeedPages:
    ld hl,wOld
    ld de,wNew
    ld b,160
.clear:
    xor a
    ld [hli],a
    ld [de],a
    inc de
    dec b
    jr nz,.clear
    ; The first ten newly transferred entries can appear on rows 0 and 1.
    ; The previous frame instead draws a row of sprites on line 143.
    ld hl,wOld
    ld de,wNew
    ld b,10
    ld c,16
.obj:
    ld a,159
    ld [hli],a
    ld a,16
    ld [de],a
    inc de
    ld a,c
    ld [hli],a
    ld [de],a
    inc de
    add 14
    ld c,a
    ld a,SOLID
    ld [hli],a
    ld [de],a
    inc de
    xor a
    ld [hli],a
    ld [de],a
    inc de
    dec b
    jr nz,.obj
    ; Interpret successive DMA words as (tile,flags). Transfer identical
    ; copies of the solid tile. As OAM entries these bytes have off-screen Y.
    ld hl,wWords
    ld b,40
.words:
    ld a,SOLID
    ld [hli],a
    xor a
    ld [hli],a
    ld a,SOLID
    ld [hli],a
    xor a
    ld [hli],a
    dec b
    jr nz,.words
    ret

RestoreOld:
    ld a,HIGH(wOld)
Restore:
    ldh [DMA],a
    REPT 165
        nop
    ENDR
    ret

Measure:
    xor a
    ld [wSum],a
    ld [wSkew],a
.skew:
    call VBlank
    ld a,[wGroup]
    cp 1
    ld a,HIGH(wNew)
    jr z,.restore
    ld a,HIGH(wOld)
.restore:
    call Restore
    call VBlank
    call EdgeTrial
    ld b,0
    ld hl,hReads
.count:
    ld a,[hli]
    and 3
    jr z,.hblank
    cp 3
    jr nz,.bad
    inc b
    ld a,b
    cp READS
    jr c,.count
.bad:
    ld a,1
    ld [wFault],a
    jr .next
.hblank:
    ld a,b
    and a
    jr z,.bad
    ld hl,wSum
    add [hl]
    ld [hl],a
.next:
    ld hl,wSkew
    inc [hl]
    ld a,[hl]
    cp 4
    jr c,.skew
    ld a,[wSum]
    ret

EdgeSetup:
    ; For replay pages, select the corresponding measured trial or its
    ; no-DMA positive control, which renders all ten objects.
    ld a,[wRef]
    and a
    jr z,.dma
    ld a,HIGH(wNew)
    call Restore
.dma:
    ld a,[wPage]
    inc a
    ld [wGroup],a
    xor a
    ld [wSkew],a
    ret

EdgeTrial:
    ld a,[wGroup]
    cp 3
    ld a,152
    jr nz,.line
    inc a
.line:
    call Arm
    ld a,[wSkew]
    ld e,a
    ld d,0
    ld hl,SkewEnd
    ld a,l
    sub e
    ld e,a
    ld a,h
    sbc d
    ld d,a
    ld hl,ControlTiming
    ld a,[wRef]
    and a
    jr nz,.ready
    ld a,[wGroup]
    cp 2
    jr c,.ready
    ld a,[wPhase]
    add a
    ld c,a
    ld b,0
    ld hl,EdgeTable
    add hl,bc
    ld a,[hli]
    ld h,[hl]
    ld l,a
.ready:
    ld c,LOW(STAT)
    ld a,HIGH(wNew)
Launch:
    ei
    halt
    nop
    di
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    ret

Arm:
    ldh [LYC],a
    ld a,$40
    ldh [STAT],a
    xor a
    ldh [$ff0f],a
    ld a,2
    ldh [$ffff],a
    ret

WordFrame:
    ; Repeat the same independently restored bus experiment every six LCD
    ; lines. Twelve aligned rows turn isolated pixels into a visible pattern.
    ld a,40
.next:
    ld [wTarget],a
    sub 3
    ld b,a
.wait:
    ldh a,[LY]
    cp b
    jr nz,.wait
    ld a,[wTarget]
    add 16
    ld hl,wOld
    ld de,4
    ld b,10
.place:
    ld [hl],a
    add hl,de
    dec b
    jr nz,.place
    call RestoreOld
    ld a,[wTarget]
    call Arm
    ld hl,WordDma
    ld a,[wPage]
    cp 4
    jr nz,.launch
    ld hl,WordControl
.launch:
    ld a,HIGH(wWords)
    call Launch
    ld a,[wTarget]
    add 6
    cp 112
    jr c,.next
    ret

INCLUDE "experiments/ppu/oam_dma_frame_start_and_obj_fetch_pixels/display.asm"
INCLUDE "experiments/ppu/oam_dma_frame_start_and_obj_fetch_pixels/timing.asm"
INCLUDE "experiments/ppu/oam_dma_frame_start_and_obj_fetch_pixels/report.asm"

SECTION "Old sprites", WRAM0[$c000]
wOld: ds 160
SECTION "New sprites", WRAM0[$c100]
wNew: ds 160
SECTION "DMA words", WRAM0[$c200]
wWords: ds 160
SECTION "Results", WRAM0[$c300]
wResults:
wDone: ds 1
wFault: ds 1
wControls: ds 2
wCurves: ds N*2
wCodes: ds 4
wPage: ds 1
wPhase: ds 1
wRef: ds 1
wKeys: ds 1
wGroup: ds 1
wSkew: ds 1
wSum: ds 1
wTarget: ds 1
wEnd:
wAgb: ds 1
SECTION "Samples", HRAM[$ff80]
hReads: ds READS
