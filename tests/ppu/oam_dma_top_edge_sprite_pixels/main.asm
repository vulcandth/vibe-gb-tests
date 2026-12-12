; Which of two adjacent sprites survives an OAM transfer ending on line 1?
DEF LCDC EQU $ff40
DEF STAT EQU $ff41
DEF LY   EQU $ff44
DEF LYC  EQU $ff45
DEF DMA  EQU $ff46
DEF MAP  EQU $9800
DEF CASES EQU 6
DEF READS EQU 16
DEF MID EQU 4

SECTION "LYC interrupt", ROM0[$48]
    jp hl
SECTION "Header", ROM0[$100]
    nop
    jp Start
    ds $150-@,0
SECTION "Top edge", ROM0[$150]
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
    ld hl,wDone
    ld b,wEnd-wDone
.clear:
    ld [hli],a
    dec b
    jr nz,.clear
    ld hl,wSource
    ld b,40
.hidden:
    ld a,160
    ld [hli],a
    xor a
    ld [hli],a
    ld [hli],a
    ld [hli],a
    dec b
    jr nz,.hidden
    ld hl,wRight+1
    ld a,$60
    ld [hli],a
    ld a,$20
    ld [hli],a
    ld a,$23
    ld [hli],a
    inc hl
    ld a,$58
    ld [hli],a
    ld a,$21
    ld [hli],a
    ld a,$23
    ld [hl],a
    ld hl,$ff80
    ld de,Transfer
    ld b,TransferEnd-Transfer
    call Copy
    call InitVideo
    ld hl,MAP+8*32+3
    ld de,Running
    call Text
    ld a,144
    ldh [$ff4a],a
    ld a,7
    ldh [$ff4b],a
    ld a,$e3
    ldh [LCDC],a

; Sample line 1 once per frame. Count the samples still in mode 3 as
; the read moves later. A valid sequence starts in mode 3 and ends in 0.
.measure:
    call VBlank
    call Top
    ld hl,wRead
    ld b,[hl]
    ld hl,wCounts
    ld d,0
    ld a,[wCase]
    ld e,a
    add hl,de
    ld a,[wMode]
    and a
    jr z,.blank
    cp 3
    jr nz,.invalid
    ld a,[hl]
    cp b
    jr nz,.invalid
    inc [hl]
    ld a,b
    cp READS-1
    jr nz,.next
    jr .invalid
.blank:
    ld a,b
    and a
    jr nz,.next
.invalid:
    ld a,1
    ld [wFault],a
.next:
    ld hl,wRead
    inc [hl]
    ld a,[hl]
    cp READS
    jr c,.measure
    xor a
    ld [hl],a
    ld hl,wCase
    inc [hl]
    ld a,[hl]
    cp CASES
    jr c,.measure
    call Report
    call VBlank
    xor a
    ldh [LCDC],a
    call Draw
    ld a,$e3
    ldh [LCDC],a
    ld a,$a5
    ld [wDone],a

; Keep the actual line-1 trial at the top. Repeat each setup twice below
; the title. Reposition both sprites to show tile row 5 at the new line.
.frame:
    call VBlank
    ld a,MID
    ld [wCase],a
    call Top
    xor a
    ld [wCase],a
    ld a,36
.repeat:
    ld [wTarget],a
    sub 6
    ld c,a
.wait:
    ldh a,[LY]
    cp c
    jr nz,.wait
    ld a,[wTarget]
    sub 2
    call Trial
    ld a,[wTarget]
    add 8
    bit 3,a
    jr nz,.repeat
    ld hl,wCase
    inc [hl]
    cp 36+16*CASES
    jr c,.repeat
    jr .frame

Top:
    ld a,1
    ld [wTarget],a
    ld a,153
Trial:
    ldh [LYC],a
    ld a,[wTarget]
    add 11
    ld b,a
    ld a,[wCase]
    and a
    jr nz,.left
    ld b,0
.left:
    ld a,b
    ld [wLeft],a
    ld a,[wCase]
    cp 2
    jr nc,.right
    ld b,0
.right:
    ld a,b
    ld [wRight],a
    ; The same pair was in OAM before and after the game transfer.
    ld a,HIGH(wSource)
    ldh [DMA],a
    REPT 165
        nop
    ENDR
    ; Controls leave the preloaded OAM alone at the chosen launch time.
    ld a,[wCase]
    cp 3
    ld a,$ef
    jr c,.patch
    ld a,LOW(DMA)
.patch:
    ldh [$ff83],a
    ld a,$40
    ldh [STAT],a
    xor a
    ldh [$ff0f],a
    ld a,2
    ldh [$ffff],a
    ld hl,wRead
    ld a,LOW(ReadStat)
    sub [hl]
    ld e,a
    ld d,HIGH(ReadStat)
    ld a,[wCase]
    add a
    ld c,a
    ld b,0
    ld hl,Launches
    add hl,bc
    ld a,[hli]
    ld h,[hl]
    ld l,a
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

; Normal speed. Match the FF82 store and busy wait from the trace.
Transfer:
    ld a,HIGH(wSource)
    ldh [DMA],a
    ld a,40
.wait:
    dec a
    jr nz,.wait
    ret
TransferEnd:
ASSERT TransferEnd-Transfer == 10

Launches:
    dw Phase1,Phase1,Phase1,Phase0,Phase1,Phase2
    FOR I, 3
Phase{d:I}:
        REPT 52+I
            nop
        ENDR
        call $ff80
        REPT 45-I
            nop
        ENDR
        ld h,d
        ld l,e
        jp hl
    ENDR

INCLUDE "tests/ppu/oam_dma_top_edge_sprite_pixels/ui.asm"
INCLUDE "lib/text.asm"
INCLUDE "lib/serial.asm"

SECTION "Read delay", ROMX, BANK[1], ALIGN[8]
Delay:
    REPT READS-1
        nop
    ENDR
ReadStat:
    ldh a,[STAT]
    reti
ASSERT HIGH(Delay) == HIGH(ReadStat)

SECTION "Top report", WRAM0[$c200]
wDone: ds 1
wFault: ds 1
wCounts: ds CASES
wCase: ds 1
wRead: ds 1
wTarget: ds 1
wMode: ds 1
wEnd:
SECTION "Sprite page", WRAM0[$c300]
wSource: ds 8*4
wRight: ds 4
wLeft: ds 4
    ds 30*4
