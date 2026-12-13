; TAG reuses the MAP trials and changes the words that can feed each OBJ.
DEF TAG_PROBE EQU 1

MACRO place_lead
    ld a,[wPage]
    and a
    jr z,.ready
    ; Page B adds an earlier, uncontended sprite. Sweep its X
    ; to vary the fetch phase of the next two, leaving them in place.
    ld a,[wSource+32]
    ld [wSource+28],a
    pop af
    push af
    ld c,a
    ld b,0
    ld hl,LeadX
    add hl,bc
    ld a,[hl]
    ld [wSource+29],a
.ready:
ENDM

MACRO seed_tags
LeadX: db 11,11,10,9,8,12
Seed:
    ld hl,wSource
    ld b,16
.prefix:
    ld a,$a0
    ld [hli],a
    ld a,9
    ld [hli],a
    dec b
    jr nz,.prefix
    ld de,Selected
    ld b,8
    call Copy
    ld a,$b0
    ld [wSource+156],a
    ld a,$40
    ld [wSource+157],a
    ld a,[wPage]
    and a
    ret z
    ld a,34
    ld [wSource+30],a
    ld a,$40
    ld [wSource+31],a
    ret
Selected: db 140,72,32,9, 140,80,33,9
ENDM

MACRO tag_masks
    ; Use the vertical flip to distinguish retaining both bytes
    ; from taking just the low byte. No setup pixels for the lead.
    ld a,$c3
    ld [$8000+16*$b0+4],a
    ld a,$66
    ld [$8000+16*34+4],a
    ret
Masks:
    FOR tile,256
        IF tile == 32 || tile == 33
            db $7e
        ELIF tile == $a0
            db $3c
        ELIF tile == $b0
            db $18
        ELIF tile == 34
            db 0
        ELIF tile == 0
            db $81
        ELSE
            db $ff
        ENDC
    ENDR
ENDM

INCLUDE "tests/ppu/oam_dma_obj_tile_fetch/source.asm"
