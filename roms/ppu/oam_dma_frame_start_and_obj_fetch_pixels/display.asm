InitDisplay:
    ld a,1
    ldh [$ff4f],a
    call ClearTileBank
    ld hl,MAP
    ld bc,1024
.attrs:
    ld a,8 ; BG uses bank 1. Unused OBJ tiles in bank 0 stay transparent.
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.attrs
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
    ld hl,$8000+16*SOLID
    ld b,16
.ruleTile:
    ld a,$ff
    ld [hli],a
    dec b
    jr nz,.ruleTile
    xor a
    ldh [$ff4f],a
    call ClearMap
    call ClearTileBank
    ld hl,$8000+16*SOLID
    ld b,16
.black:
    ld a,$ff
    ld [hli],a
    dec b
    jr nz,.black
    ld b,16
.white:
    xor a
    ld [hli],a
    dec b
    jr nz,.white
    ld a,$80
    ldh [$ff68],a
    ldh [$ff6a],a
    ; White index 0, three black inks. All eight OBJ palettes identical.
    ld b,8
.pal:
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
    jr nz,.pal
    ret
ClearTileBank:
    ld hl,$8000
    ld bc,256*16
.objTiles:
    xor a
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.objTiles
    ret

ClearMap:
    ld hl,MAP
    ld bc,1024
.clear:
    xor a
    ld [hli],a
    dec bc
    ld a,b
    or c
    jr nz,.clear
    ret

Keys:
    ld a,$20
    ldh [$ff00],a
    call StablePad
    ld b,a
    ld a,$10
    ldh [$ff00],a
    call StablePad
    and 1
    swap a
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
    ret z
    ld hl,wPage
    bit 0,c
    jr z,.left
    inc [hl]
    ld a,[hl]
    cp 5
    jr c,.page
    ld [hl],0
    jr .page
.left:
    bit 1,c
    jr z,.phase
    ld a,[hl]
    and a
    jr nz,.downPage
    ld [hl],5
.downPage:
    dec [hl]
.page:
    xor a
    ld [wRef],a
    jr Draw
.phase:
    ld a,[hl]
    dec a
    cp 2
    ret nc
    ld hl,wPhase
    bit 2,c
    jr z,.down
    inc [hl]
    jr .wrap
.down:
    bit 3,c
    jr z,.reference
    dec [hl]
.wrap:
    ld a,[hl]
    and N-1
    ld [hl],a
    jr Draw
.reference:
    bit 4,c
    ret z
    ld hl,wRef
    ld a,[hl]
    xor 1
    ld [hl],a
    jr Draw
StablePad:
    REPT 4
        ldh a,[$ff00]
    ENDR
    cpl
    and $0f
    ret

Draw:
    call VBlank
    xor a
    ldh [LCDC],a
    call ClearMap
    call SeedPages
    call RestoreOld
    ld hl,MAP+1*32+1
    ld a,[wPage]
    and a
    jr nz,.live
    ld de,Edge
    ld a,[wFault]
    and a
    jr z,.summary
    ld de,Check
.summary:
    call Text
    ld hl,MAP+5*32+1
    ld de,Row0
    call Text
    ld a,[wCodes]
    call HexByte
    ld a,[wCodes+1]
    call HexByte
    ld hl,MAP+9*32+1
    ld de,Row1
    call Text
    ld a,[wCodes+2]
    call HexByte
    ld a,[wCodes+3]
    call HexByte
    ld hl,MAP+13*32+1
    ld de,Ctrl
    call Text
    ld a,[wControls]
    call HexByte
    ld a,[wControls+1]
    call HexByte
    ld a,$91
    ldh [LCDC],a
    ret
.live:
    cp 3
    jr nc,.word
    ld hl,MAP+4*32+1
    ld de,Row0
    dec a
    jr z,.row
    ld de,Row1
.row:
    call Text
    ld de,DmaLabel
    ld a,[wRef]
    and a
    jr z,.mode
    ld de,Ref
.mode:
    call Text
    ld hl,MAP+8*32+1
    ld de,Phase
    call Text
    ld a,[wPhase]
    call HexByte
    ld hl,MAP+12*32+1
    ld de,Time
    call Text
    ld hl,wCurves
    ld a,[wPage]
    cp 1
    jr z,.time
    ld hl,wCurves+N
.time:
    ld a,[wRef]
    and a
    ld a,[wControls+1]
    jr nz,.value
    ld a,[wPhase]
    ld c,a
    ld b,0
    add hl,bc
    ld a,[hl]
.value:
    ld hl,MAP+12*32+11
    call HexByte
    ; A reference rule below the first two rows locates the ten OBJ columns.
    ld hl,MAP+32
    ld b,20
.rule:
    ld [hl],SOLID
    inc hl
    dec b
    jr nz,.rule
    jr .on
.word:
    ld de,Word
    cp 3
    jr z,.title
    ld de,Control
.title:
    call Text
    ld hl,MAP+15*32+1
IF DEF(HARDWARE_VERDICT)
    push hl
    call TimingMatches
    pop hl
    ld de,TimeFail
    jr nz,.footer
    ld de,TimePass
.footer:
ELSE
    ld de,Stripe
ENDC
    call Text
.on:
    ld a,$93
    ldh [LCDC],a
    ret

Edge: db "EDGE 01",0
Check: db "CHECK",0
Row0: db "ROW0 ",0
Row1: db "ROW1 ",0
Ctrl: db "CTRL ",0
DmaLabel: db "DMA",0
Ref: db "REF",0
Phase: db "PHASE ",0
Time: db "TIME ",0
Word: db "WORD DMA",0
Control: db "WORD CTRL",0
IF DEF(HARDWARE_VERDICT)
TimePass: db "TIME PASS",0
TimeFail: db "TIME FAIL",0
ELSE
Stripe: db "BARS",0
ENDC
Running: db "RUNNING",0

INCLUDE "lib/text.asm"
INCLUDE "lib/crc16.asm"
Font: INCBIN "build/font.bin"
FontEnd:
