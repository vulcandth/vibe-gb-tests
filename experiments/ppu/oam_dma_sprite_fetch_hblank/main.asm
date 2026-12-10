DEF rIF   EQU $ff0f
DEF rLCDC EQU $ff40
DEF rSTAT EQU $ff41
DEF rLY   EQU $ff44
DEF rLYC  EQU $ff45
DEF rDMA  EQU $ff46
DEF rIE   EQU $ffff
DEF PHASES EQU 24
DEF READS EQU 12
DEF GROUPS EQU 3

SECTION "STAT interrupt", ROM0[$0048]
    jp hl

SECTION "Cartridge header", ROM0[$0100]
    nop
    jp Start
    ds $0150 - @, 0

SECTION "Survey", ROM0[$0150]
Start:
    di
    ld sp, $fffe
    ; Retail color boot ROMs leave bit 0 of B set on Game Boy Advance.
    ld a,b
    and 1
    ld [wAgb],a
    xor a
    ldh [rIE], a
    ldh [rSTAT], a
    ; Retail CGB and AGB boot ROMs start the cartridge in normal speed.
    call WaitVBlank
    xor a
    ldh [rLCDC], a
    ldh [$ff4f], a
    ldh [$ff42], a
    ldh [$ff43], a
    ldh [$ff4a], a
    ldh [$ff4b], a
    ld hl, wReport
    ld b, wReportEnd - wReport
.clearReport:
    ld [hli], a
    dec b
    jr nz, .clearReport
    call InitDisplay
    ld a, $93
    ldh [rLCDC], a
    ; Empty and ten-object no-DMA runs bracket the useful timing range.
    xor a
    ld [wGroup], a
.group:
    call SeedScene
    xor a
    ld [wPhase], a
.phase:
    xor a
    ld [wSum], a
    ld [wSkew], a
.skew:
    call Trial
    ld hl, wSum
    add [hl]
    ld [hl], a
    ld hl, wSkew
    inc [hl]
    ld a,[hl]
    cp 4
    jr nz,.skew

    ld a,[wGroup]
    ld b,a
    cp 2
    jr nc,.profile
    ld hl,wControls
    ld c,a
    ld b,0
    add hl,bc
    ld a,[wSum]
    ld [hl],a
    jr .nextGroup
.profile:
    sub 2
    ld hl,wCurves
    ld de,PHASES
    jr z,.point
.groupOffset:
    add hl,de
    dec a
    jr nz,.groupOffset
.point:
    ld a,[wPhase]
    ld c,a
    ld b,0
    add hl,bc
    ld a,[wSum]
    ld [hl],a
    ld hl,wPhase
    inc [hl]
    ld a,[hl]
    cp PHASES
    jr nz,.phase
.nextGroup:
    ld hl,wGroup
    inc [hl]
    ld a,[hl]
    cp GROUPS + 2
    jr nz,.group
    call Finish
.hold:
    jr .hold

WaitVBlank:
    ; Wait for a fresh interval even when called from within VBlank.
    ldh a,[rLY]
    cp 144
    jr nc,WaitVBlank
.wait:
    ldh a,[rLY]
    cp 144
    jr nz,.wait
    ret

; Build two aligned WRAM DMA pages. The previous line's OBJ tile and flags,
; its X/Y selection and the words supplied by DMA are separate test inputs.
SeedScene:
    ld hl,wOldOAM
    ld de,wNewOAM
    ld a,[wGroup]
    cp 4
    ld a,40 + 16
    jr nz,.target
    ld a,16
.target:
    ld [wTargetY],a
    ld b,40
.entry:
    ld a,[wTargetY]
    ld c,a
    ld a,[wGroup]
    and a
    jr z,.hidden
    cp 1
    jr z,.y
    cp 3
    jr z,.carry
    cp 4
    jr nz,.alternating
    ; Seed late visible-line fetches before the VBlank-to-line-0 transition.
    bit 0,b
    jr nz,.y
    ld a,159
    jr .oldY
.carry:
    ; Five objects span both rows, so DMA can interrupt a live fetch.
    ld a,b
    and 7
    jr nz,.hidden
    ld a,c
    dec a
    jr .oldY
.alternating:
    bit 0,b
    jr z,.hidden
.y:
    ld a,c
    jr .oldY
.hidden:
    xor a
.oldY:
    ld [hli],a
    ld a,b
    and 2
    jr z,.newY
    ld a,c
.newY:
    ld [de],a
    inc de
    ld a,b
    add a
    add a
    add 8
    ld [hli],a
    ld [de],a
    inc de
    ; Some tile indices also decode as in-range Y coordinates on the
    ; following scan. This makes the held OAM word observable.
    ld a,b
    and 2
    jr z,.oldTile
    ld a,c
.oldTile:
    ld [hli],a
    ld a,b
    and 4
    jr z,.newTile
    ld a,c
.newTile:
    ld [de],a
    inc de
    xor a
    ld [hli],a
    ld [de],a
    inc de
    dec b
    jr nz,.entry
    ret

Trial:
    call WaitVBlank
    ld a,HIGH(wOldOAM)
    ldh [rDMA],a
    REPT 165
        nop
    ENDR
    ld a,[wGroup]
    cp 4
    jr nz,.regular
    ; The last visible line must actually render with the restored OAM.
    call WaitVBlank
    ld a,152
    jr .compare
.regular:
    ld a,39
.compare:
    ldh [rLYC],a
    ld a,$40
    ldh [rSTAT],a
    xor a
    ldh [rIF],a
    ld a,2
    ldh [rIE],a
    ; DE selects 0..3 additional M-cycles before the first STAT read.
    ld a,[wSkew]
    ld e,a
    ld d,0
    ld hl,ReadPadEnd
    ld a,l
    sub e
    ld e,a
    ld a,h
    sbc d
    ld d,a
    ld a,[wGroup]
    ld hl,ControlTiming
    cp 2
    jr c,.armed
    ld hl,TimingTable
    sub 2
    ld bc,PHASES * 2
    jr z,.inGroup
.next:
    add hl,bc
    dec a
    jr nz,.next
.inGroup:
    ld a,[wPhase]
    add a
    ld c,a
    ld b,0
    add hl,bc
    ld a,[hli]
    ld h,[hl]
    ld l,a
.armed:
    ld c,LOW(rSTAT)
    ld a,HIGH(wNewOAM)
    ei
    halt
    nop
    di
    xor a
    ldh [rIE],a
    ldh [rSTAT],a
    ; hReads must start in transfer, then reach HBlank.
    ld hl,hReads
    ld b,0
.count:
    ld a,[hli]
    and 3
    jr z,.end
    cp 3
    jr nz,.bad
    inc b
    ld a,b
    cp READS
    jr c,.count
.bad:
    ld a,1
    ld [wFault],a
    xor a
    ret
.end:
    ld a,b
    and a
    jr z,.bad
    ret

INCLUDE "experiments/ppu/oam_dma_sprite_fetch_hblank/probes.asm"
INCLUDE "experiments/ppu/oam_dma_sprite_fetch_hblank/display.asm"

SECTION "DMA pages", WRAM0[$c000]
wNewOAM: ds 160
    ds $100-160
wOldOAM: ds 160
SECTION "Results", WRAM0[$c200]
wReport:
wDone: ds 1
wFault: ds 1
wControls: ds 2
wCurves: ds PHASES * GROUPS
wGroup: ds 1
wPhase: ds 1
wSkew: ds 1
wSum: ds 1
wTargetY: ds 1
wCodes: ds GROUPS * 2
wPage: ds 1
wKeys: ds 1
wReportEnd:
wAgb: ds 1
IF DEF(HARDWARE_VERDICT)
wFailed: ds 1
ENDC
SECTION "STAT samples", HRAM[$ff80]
hReads: ds READS
