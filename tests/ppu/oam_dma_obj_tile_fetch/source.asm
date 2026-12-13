; MAP 01 probes the blank left marker in BUS B. Both pages use its
; positions. On page B every preceding word is identical, even across
; boundaries between entries. Y=0 keeps these entries off screen.
DEF SOURCE_PROBE EQU 1
INCLUDE "tests/ppu/oam_dma_obj_tile_fetch/main.asm"

SECTION "Source markers", ROM0
SourceMarkers:
    ; ClearVram zeroed the other bitplane. Fill all eight rows of every
    ; possible OBJ tile. The caller runs this once per VRAM bank.
    ld hl,$8000
    ld de,Masks
.tile:
    ld a,[de]
    inc de
    REPT 8
        ld [hli],a
        inc hl
    ENDR
    bit 4,h
    jr z,.tile
IF DEF(TAG_PROBE)
    tag_masks
ELSE
    ret

Masks:
    FOR tile, 256
        IF tile == 32 || tile == 33
            db $7e ; original sprite
        ELIF tile == 0 || tile == 60 || tile == 68 || tile == 76 || tile == 84
            db $66 ; preceding Y coordinate or uniform word
        ELIF (tile >= 4 && tile <= 7) || (tile >= 12 && tile <= 15)
            db $3c ; preceding tile
        ELIF tile == 9 || tile == 72 || tile == 80
            db $81 ; preceding flags or X
        ELIF tile == $ff
            db $c3 ; all bits set
        ELSE
            db $ff ; other
        ENDC
    ENDR
ENDC
ASSERT @-Masks == 256

; MAP gives every OBJ row ink. Cover setup lines with white, high-priority
; window pixels. The actual sample lines still have color index zero.
MaskSetupLines:
    ld a,$84 ; BG palette 0, color 2
    ldh [$ff68],a
    ld a,$ff
    ldh [$ff69],a
    ld a,$7f
    ldh [$ff69],a
    ld a,1
    ldh [$ff4f],a
    ld hl,$9000 ; signed window tiles 0..2, bank 1
    ld a,$ff
    REPT 24
        inc hl
        ld [hli],a
    ENDR
    xor a
    ld [$9000+2*4+1],a ; tile 0 exposes line 4 of each repeat
    ld [$9020+2*1+1],a ; tile 2 exposes line 129
    ld a,$88 ; priority and bank 1
    FOR row, 2, 17
        ld [MAP+32*row+8],a
        ld [MAP+32*row+9],a
    ENDR
    xor a
    ldh [$ff4f],a
    ; Erasing the busy label drew four different space tiles.
    FOR row, 7, 9
        ld [MAP+32*row+8],a
        ld [MAP+32*row+9],a
    ENDR
    ; The map is already zero above GAME. Tile 1 covers its setup.
    ld a,1
    ld [MAP+32*15+8],a
    ld [MAP+32*15+9],a
    inc a
    ld [MAP+32*16+8],a
    ld [MAP+32*16+9],a
    ret
