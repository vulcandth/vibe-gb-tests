VBlank:
    ldh a,[LY]
    cp 144
    jr nc,VBlank
.wait:
    ldh a,[LY]
    cp 144
    jr nz,.wait
    ret

Copy:
    ld a,[de]
    ld [hli],a
    inc de
    dec b
    jr nz,Copy
    ret

InitVideo:
    ld a,1
    ldh [$ff4f],a
    call ClearMap
    xor a
    ldh [$ff4f],a
    call ClearMap
    ; LCDC bit 4 is clear. Signed font tiles wrap from $97ff to $8800.
    ld hl,$9000
    ld de,Font
    ld bc,FontEnd-Font
.copy:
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
    jr nz,.copy
    ld hl,$8200
    ld de,Stripes
    ld b,32
    call Copy
    ld a,$80
    ldh [$ff68],a
    ld a,$80+3*8
    ldh [$ff6a],a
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
    ret

; Only row 5 is opaque. With X flip the left stripe spans X=83..87.
Stripes:
    ds 10,0
    db $7e,$7e
    ds 4,0
    ds 10,0
    db $f8,$f8
    ds 4,0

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

Report:
    ld hl,Title
.label:
    ld a,[hli]
    and a
    jr z,.data
    call SendByte
    jr .label
.data:
    ld hl,wFault
    ld b,CASES+1
.send:
    ld a,' '
    call SendByte
    ld a,[hli]
    call SendHex
    dec b
    jr nz,.send
    ld a,10
    jp SendByte

Draw:
    call ClearMap
    ld hl,MAP+32+4
    ld de,Title
    ld a,[wFault]
    and a
    jr z,.title
    ld de,Check
.title:
    call Text
    FOR I, CASES
        ld hl,MAP+(4+2*I)*32+1
        ld de,Labels+5*I
        call Text
        ld hl,MAP+(4+2*I)*32+15
        ld a,[wCounts+I]
        call HexByte
    ENDR
    ret

Title: db "TOP 01",0
Check: db "CHECK",0
Running: db "RUNNING",0
Labels: db "OFF ",0,"ONE ",0,"BOTH",0,"282 ",0,"286 ",0,"290 ",0
Font: INCBIN "build/font.bin"
FontEnd:
