; Which tile supplies pixels if DMA starts between sprite selection and fetch?
DEF LCDC EQU $ff40
DEF STAT EQU $ff41
DEF LY   EQU $ff44
DEF LYC  EQU $ff45
DEF DMA  EQU $ff46
DEF MAP  EQU $9c00
DEF READS EQU 16

SECTION "STAT jump", ROM0[$48]
    jp hl
SECTION "Header", ROM0[$100]
    nop
    jp Start
    ds $150-@,0
SECTION "OBJ bus", ROM0[$150]
Start:
    di
    ld sp,$fffe
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    call VBlank
    xor a
    ldh [LCDC],a
    ldh [$ff42],a
    ldh [$ff43],a
    ldh [$ff4a],a
    ld hl,wDone
    ld b,wEnd-wDone
.zero:
    ld [hli],a
    dec b
    jr nz,.zero
    ld hl,wSource
    ld b,160
.clear:
    ld [hli],a
    dec b
    jr nz,.clear
    ld a,7
    ldh [$ff4b],a
    ld hl,$ff80
    ld de,Transfer
    ld b,TransferEnd-Transfer
    call Copy
    call InitVideo
    ld hl,MAP+7*32+3
    ld de,Busy
    call Text
    ld a,$e3
    ldh [LCDC],a

; For each layout, time the no-transfer control and the traced transfer.
; Each sample runs in its own frame with line 129 as the target.
.measure:
    call VBlank
    ld a,[wGroup]
    srl a
    ld [wPage],a
    call Seed
    ld a,129
    ld [wTarget],a
    ld a,[wGroup]
    and 1
    jr z,.control
    ld a,3
.control:
    call Trial
    ld a,[wGroup]
    ld e,a
    ld d,0
    ld hl,wCounts
    add hl,de
    ld a,[wSample]
    ld b,a
    ld a,[wMode]
    and a
    jr z,.blank
    cp 3
    jr nz,.fault
    ld a,[hl]
    cp b
    jr nz,.fault
    inc [hl]
    ld a,b
    cp READS-1
    jr c,.next
    jr .fault
.blank:
    ld a,b
    and a
    jr nz,.next
.fault:
    ld a,1
    ld [wFault],a
.next:
    ld hl,wSample
    inc [hl]
    ld a,[hl]
    cp READS
    jr c,.measure
    xor a
    ld [hl],a
    ld hl,wGroup
    inc [hl]
    ld a,[hl]
    cp 4
    jr c,.measure
    call Report
    call VBlank
    xor a
    ldh [LCDC],a
    ld [wPage],a
    call Draw
    ld a,$e3
    ldh [LCDC],a
    ld a,$a5
    ld [wDone],a

.frame:
    call VBlank
    call Keys
    call Seed
IF !DEF(TAG_PROBE)
    ; Hide earlier entries on repeat lines. Tile 0 marks position
    ; words that could be fetched in this sweep.
    ld hl,wSource
    ld de,4
    ld b,8
    xor a
.hide:
    ld [hl],a
    add hl,de
    dec b
    jr nz,.hide
ENDC
    ld a,20
.row:
    ld [wTarget],a
    sub 5
    ld c,a
.wait:
    ldh a,[LY]
    cp c
    jr nz,.wait
    ld a,[wTarget]
    sub 20
    swap a
    and 7
    call Trial
    ld a,[wTarget]
    add 8
    cp 116
    jr c,.row
    call Seed
    ; Preserve the actual scanline as a separate check below the repeats.
    ld a,129
    ld [wTarget],a
    ld a,3
    call Trial
    jr .frame

; A selects CTRL or one of five adjacent launch times. The input to DMA
; matches the preloaded list. Only the launch destination differs on CTRL.
Trial:
    push af
    ld a,[wTarget]
    add 11
    ld [wSource+32],a
    ld [wSource+36],a
IF DEF(TAG_PROBE)
    place_lead
ENDC
    ld a,HIGH(wSource)
    ldh [DMA],a
    REPT 165
        nop
    ENDR
    pop af
    ld c,a
    and a
    ld a,LOW(DMA)
    jr nz,.dma
    ld a,$ef
.dma:
    ldh [$ff83],a
    ld b,0
    ld hl,Phases
    add hl,bc
    ld c,[hl]
    ; Start later by one M-cycle, skip one more NOP after the write.
    ; Each successive STAT sample instead skips one fewer NOP.
    ld a,READS-1
    add c
    ld hl,wSample
    sub [hl]
    ldh [$ff80+Skip-Transfer],a
    ld hl,Offsets
    add hl,bc
    ld l,[hl]
    ld h,HIGH(Delays)
    ld a,[wTarget]
    ldh [LYC],a
    ld a,$40
    ldh [STAT],a
    xor a
    ldh [$ff0f],a
    ld a,2
    ldh [$ffff],a
    ei
    halt
    nop
    di
    and 3
    ld [wMode],a
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    ret

; The IRQ jumps to a fixed delay. The HRAM jump compensates for the launch
; shift inside HRAM so every phase samples STAT at the same dots.
Phases: db 2,0,1,2,3,4
Offsets:
    db LOW(Phase0),LOW(Phase1),LOW(Phase2),LOW(Phase3),LOW(Phase4)
SECTION "Timed launches", ROM0, ALIGN[8]
Delays:
    FOR i, 5
Phase{d:i}:
        REPT 11+i
            nop
        ENDR
        call $ff80
        reti
    ENDR
ASSERT HIGH(Phase4) == HIGH(Delays)
Transfer:
    ld a,HIGH(wSource)
    ldh [DMA],a
    ; The patched displacement skips NOPs for later launches.
    db $18
Skip:
    db 0
    REPT READS-1+4+27
        nop
    ENDR
    ldh a,[STAT]
    ld b,a
    ld a,36
.wait:
    dec a
    jr nz,.wait
    ld a,b
    ret
TransferEnd:
ASSERT TransferEnd-Transfer < $6f

IF DEF(TAG_PROBE)
    seed_tags
ELSE
Seed:
    ld hl,wSource
    ld de,LayoutA
    ld a,[wPage]
    and a
    jr z,.copy
    ld de,LayoutB
.copy:
    ld b,LayoutB-LayoutA
    jp Copy

; Two 8x8 sprites in slots 8 and 9. The preceding entries supply the
; competing words. Entries after slot 9 are zero and outside the sweep.
MACRO crystal_right_layout
    db 76,72,4,9, 76,80,5,9, 84,72,6,9, 84,80,7,9
    db 60,72,12,9, 60,80,13,9, 68,72,14,9, 68,80,15,9
    db 140,72,32,9, 140,80,33,9
ENDM

LayoutA:
IF DEF(SOURCE_PROBE)
    ; MAP A retains the original BUS B scene.
    crystal_right_layout
LayoutB:
    REPT 8
        db 0,9,0,9
    ENDR
    db 140,72,32,9, 140,80,33,9
ELSE
    db 76,72,4,9, 76,80,5,9, 84,72,6,9, 84,80,7,9
    db 60,72,60,9, 60,80,61,9, 68,72,62,9, 68,80,63,9
    db 140,32,68,$29, 140,24,69,$29
LayoutB:
    crystal_right_layout

ENDC
ASSERT LayoutB-LayoutA == 40
ASSERT @-LayoutB == 40
ENDC

IF DEF(BUS_VERIFIER)
; The CPU can only check STAT. The two live pages independently test pixels.
; Return Z iff all four sweeps were valid and each had five mode 3 samples.
CheckTiming:
    ld a,[wFault]
    and a
    ret nz
    ld hl,wCounts
IF DEF(TAG_PROBE)
    ; The leading sprite on page B extends mode 3 in both sweeps.
    FOR count, 0, 4
        ld a,[hli]
        cp 5 + 2 * (count >= 2)
        ret nz
    ENDR
ELSE
    ld b,4
.loop:
    ld a,[hli]
    cp 5
    ret nz
    dec b
    jr nz,.loop
ENDC
    ret

Report:
    call CheckTiming
    ld de,PassLine
    jr z,.send
    ld de,FailLine
.send:
    ld a,[de]
    inc de
    call SendByte
    ld a,[de]
    and a
    jr nz,.send
    ret
IF DEF(TAG_PROBE)
PassLine: db "PASS TIME TAG",10,0
FailLine: db "FAIL TIME TAG",10,0
ELIF DEF(SOURCE_PROBE)
PassLine: db "PASS TIME MAP",10,0
FailLine: db "FAIL TIME MAP",10,0
ELSE
PassLine: db "PASS TIME BUS",10,0
FailLine: db "FAIL TIME BUS",10,0
ENDC
ELSE
Report:
    ld de,Prefix
.send:
    ld a,[de]
    and a
    jr z,.data
    inc de
    call SendByte
    jr .send
.data:
    ld hl,wFault
    ld b,5
.loop:
    ld a,' '
    call SendByte
    ld a,[hli]
    call SendHex
    dec b
    jr nz,.loop
    ld a,10
    jp SendByte
IF DEF(TAG_PROBE)
Prefix: db "TAG 01",0
ELIF DEF(SOURCE_PROBE)
Prefix: db "MAP 01",0
ELSE
Prefix: db "BUS 01",0
ENDC
ENDC

INCLUDE "tests/ppu/oam_dma_obj_tile_fetch/display.asm"
INCLUDE "lib/text.asm"
INCLUDE "lib/serial.asm"
SECTION "OBJ fetch report", WRAM0[$c200]
wDone: ds 1
wFault: ds 1
wCounts: ds 4
wPage: ds 1
wGroup: ds 1
wSample: ds 1
wTarget: ds 1
wMode: ds 1
wEnd:
SECTION "DMA page", WRAM0[$c400]
wSource: ds 160
