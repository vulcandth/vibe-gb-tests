DEF LCDC EQU $ff40
DEF STAT EQU $ff41
DEF LY   EQU $ff44
DEF LYC  EQU $ff45
DEF DMA  EQU $ff46
DEF MAP  EQU $9800
DEF PHASES EQU 5
DEF STROBES EQU 16
DEF CASES EQU 3

SECTION "LCD interrupt", ROM0[$48]
    jp hl
SECTION "Cartridge header", ROM0[$100]
    nop
    jp Start
    ds $150-@,0
SECTION "Experiment", ROM0[$150]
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
    ld hl,wEmpty
    ld b,160
    call Zero
    ld hl,wSource
    ld b,160
    call Zero
    ld hl,wDone
    ld b,wEnd-wDone
    call Zero
    ld hl,$ff80
    ld de,Transfer
    ld b,TransferEnd-Transfer
.copy:
    ld a,[de]
    inc de
    ld [hli],a
    dec b
    jr nz,.copy
    call InitVideo
    ld hl,MAP+8*32+2
    ld de,Running
    call Text
    ld a,144
    ldh [$ff4a],a
    ld a,7
    ldh [$ff4b],a
    ld a,$e3
    ldh [LCDC],a
    ; The compact report fits on one WRAM page, including every mask.
    ld hl,wMasks
    ld a,l
    ld [wOut],a
.scene:
    call LoadScene
    call Calibrate
    xor a
    ld [wTail],a
.tail:
    xor a
    ld [wNeighbor],a
.slot:
    xor a
    ld [wPresent],a
.pair:
    call Prepare
    xor a
    ld [wPhase],a
    ld [wMask],a
    ld a,1
    ld [wBit],a
.phase:
    call Trial
    cp 3
    jr nz,.next
    ld hl,wMask
    ld a,[wBit]
    or [hl]
    ld [hl],a
.next:
    ld hl,wBit
    sla [hl]
    ld hl,wPhase
    inc [hl]
    ld a,[hl]
    cp PHASES
    jr c,.phase
    ld a,[wOut]
    ld l,a
    ld h,HIGH(wMasks)
    ld a,[wMask]
    ld [hli],a
    ld a,l
    ld [wOut],a
    ld hl,wPresent
    inc [hl]
    ld a,[hl]
    cp 2
    jr c,.pair
    ld hl,wNeighbor
    inc [hl]
    ld a,[hl]
    cp 3
    jr c,.slot
    ld hl,wTail
    inc [hl]
    ld a,[hl]
    cp 2
    jr c,.tail
    ld hl,wScene
    inc [hl]
    ld a,[hl]
    cp CASES
    jr c,.scene
    call Report
    call Draw
    ld a,$a5
    ld [wDone],a
IF DEF(SLOT_VERIFIER)
.finished:
    jr .finished
ELSE
.loop:
    call VBlank
    ld a,$20
    ldh [$ff00],a
    REPT 4
        ldh a,[$ff00]
    ENDR
    cpl
    and 3
    ld b,a
    ld a,[wKeys]
    cpl
    and b
    ld c,a
    ld a,b
    ld [wKeys],a
    ld a,$30
    ldh [$ff00],a
    bit 0,c
    jr z,.left
    ld a,[wPage]
    inc a
    cp 7
    jr c,.page
    xor a
    jr .page
.left:
    bit 1,c
    jr z,.loop
    ld a,[wPage]
    and a
    jr nz,.back
    ld a,7
.back:
    dec a
.page:
    ld [wPage],a
    call Draw
    jr .loop

ENDC

Zero:
    xor a
.loop:
    ld [hli],a
    dec b
    jr nz,.loop
    ret

; Row 1/slot 7, row 0/slot 3, row 1/slot 3, in replay order.
; First slot is the neighbor immediately before the disputed slot.
Scenes:
    db 153,6,$0d,$4e,2
    db 152,2,$0e,$12,0
    db 153,2,$0c,$0b,0
LoadScene:
    ld a,[wScene]
    ld c,a
    add a
    add a
    add c
    ld c,a
    ld b,0
    ld hl,Scenes
    add hl,bc
    ld de,wLine
    ld b,5
.copy:
    ld a,[hli]
    ld [de],a
    inc de
    dec b
    jr nz,.copy
    ret

Prepare:
    ld hl,wSource
    ld b,160
    call Zero
    ld a,[wTail]
    and a
    jr z,.slot
    ; Last source word is a plausible Y/X at a different horizontal position.
    ; Entry 39 itself has Y=0 and cannot enter the line from ordinary OAM.
    ld a,16
    ld [wSource+158],a
    ld a,96
    ld [wSource+159],a
.slot:
    ld a,[wFirstSlot]
    ld hl,wNeighbor
    add [hl]
    add a
    add a
    ld l,a
    ld h,HIGH(wSource)
    ld a,[wPresent]
    and a
    jr z,.y
    ld a,[wY]
.y:
    ld [hli],a
    ld a,[wX]
    ld [hli],a
    ld a,$f0 ; solid object tile
    ld [hl],a
    ret

; Find a fixed STAT read that distinguishes one eligible sprite from none
; without overlapping DMA. Run every strobe and check both endpoints too.
Calibrate:
    ld a,1
    ld [wControl],a
    ld [wNeighbor],a
    xor a
    ld [wTail],a
    ld [wPhase],a
    ld [wStrobe],a
    ld a,$ff
    ld [wChosen],a
.scan:
    xor a
    ld [wPresent],a
    call Prepare
    call Trial
    ld [wEmptyMode],a
    ld a,1
    ld [wPresent],a
    call Prepare
    call Trial
    ld b,a
    ld a,[wEmptyMode]
    ld c,a
    ld a,[wStrobe]
    and a
    jr nz,.last
    ld a,b
    and c
    cp 3
    call nz,Fault
.last:
    ld a,[wStrobe]
    cp STROBES-1
    jr nz,.choose
    ld a,b
    or c
    call nz,Fault
.choose:
    ld a,b
    cp 3
    jr nz,.next
    ld a,c
    and a
    jr nz,.next
    ld a,[wChosen]
    cp $ff
    jr nz,.next
    ld a,[wStrobe]
    ld [wChosen],a
.next:
    ld hl,wStrobe
    inc [hl]
    ld a,[hl]
    cp STROBES
    jr c,.scan
    ld a,[wChosen]
    cp $ff
    jr nz,.save
    call Fault
    xor a
.save:
    ld [wStrobe],a
    ld b,a
    ld a,[wScene]
    add LOW(wCal)
    ld l,a
    ld h,HIGH(wCal)
    ld [hl],b
    xor a
    ld [wControl],a
    ret
Fault:
    ld a,1
    ld [wFault],a
    ret

Trial:
    call VBlank
    ld a,[wControl]
    and a
    ld a,HIGH(wEmpty)
    jr z,.restore
    ld a,HIGH(wSource)
.restore:
    ldh [DMA],a
    REPT 165
        nop
    ENDR
    ; Same ten-byte HRAM routine and instruction address as Gold. Controls
    ; redirect only the FF46 store to an unused HRAM byte.
    ld a,[wControl]
    and a
    ld a,$46
    jr z,.patch
    ld a,$ef
.patch:
    ldh [$ff83],a
    ld a,[wLine]
    ldh [LYC],a
    ld a,$40
    ldh [STAT],a
    xor a
    ldh [$ff0f],a
    ld a,2
    ldh [$ffff],a
    ld hl,wStrobe
    ld a,LOW(ReadStat)
    sub [hl]
    ld e,a
    ; ReadStat and the NOP sled share one 256-byte page (link-time assertion).
    ld d,HIGH(ReadStat)
    ld hl,wBias
    ld a,[wPhase]
    add [hl]
    add a
    ld c,a
    ld b,0
    ld hl,LaunchTable
    add hl,bc
    ld a,[hli]
    ld h,[hl]
    ld l,a
    ei
    halt
    nop
    di
    ld b,a
    xor a
    ldh [$ffff],a
    ldh [STAT],a
    ld a,b
    and 3
    ret z
    cp 3
    ret z
    call Fault
    ld a,$ff
    ret

Transfer:
    ld a,HIGH(wSource)
    ldh [DMA],a
    ld a,40
.wait:
    dec a
    jr nz,.wait
    ret
TransferEnd:

INCLUDE "experiments/ppu/oam_dma_release_sprite_selection/ui.asm"
INCLUDE "lib/text.asm"
INCLUDE "lib/serial.asm"
INCLUDE "lib/crc16.asm"

SECTION "Phase sweep", ROMX, BANK[1]
LaunchTable:
    FOR I, 7
        dw Phase{d:I}
    ENDR
    FOR I, 7
Phase{d:I}:
        REPT 48+I
            nop
        ENDR
        call $ff80
        REPT 43-I
            nop
        ENDR
        ld h,d
        ld l,e
        jp hl
    ENDR
SECTION "STAT sample", ROMX, BANK[1], ALIGN[8]
StrobeStart:
    REPT STROBES-1
        nop
    ENDR
ReadStat:
    ldh a,[STAT]
    reti
ASSERT HIGH(ReadStat) == HIGH(StrobeStart)

SECTION "Pre-transfer sprites", WRAM0[$c000]
wEmpty: ds 160
SECTION "DMA from Gold's source page", WRAM0[$c300]
wSource: ds 160
SECTION "Report", WRAM0[$c200]
wDone: ds 1
wFault: ds 1
wCal: ds 3
wMasks: ds 36
wScene: ds 1
wControl: ds 1
wPresent: ds 1
wNeighbor: ds 1
wTail: ds 1
wMask: ds 1
wBit: ds 1
wOut: ds 1
wPhase: ds 1
wStrobe: ds 1
wChosen: ds 1
wEmptyMode: ds 1
wLine: ds 1
wFirstSlot: ds 1
wY: ds 1
wX: ds 1
wBias: ds 1
wPage: ds 1
wKeys: ds 1
wEnd:
ASSERT HIGH(wDone) == HIGH(wEnd-1)
ASSERT TransferEnd-Transfer == 10
