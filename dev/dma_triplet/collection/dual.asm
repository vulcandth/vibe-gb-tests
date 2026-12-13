; Both images use jp hl for the STAT interrupt at $48. The selector
; runs before either image sets up interrupts and never runs again.
SECTION "Combined", ROM0[$0000]
    INCBIN "triplet.gbc",0,$100
    nop
    jp Choose
    ds $150-@,0
    INCBIN "triplet.gbc",$150,$1400-$150
Choose:
    di
    ld a,$10
    ldh [$ff00],a
    REPT 8
        ldh a,[$ff00]
    ENDR
    bit 0,a
    ld a,$30
    ldh [$ff00],a
    jp z,$1550 ; A held at boot selects MAP 01
    jp $150
    ds $1550-@,0
    INCBIN "shifted.gbc",$1550,$4000-$1550
