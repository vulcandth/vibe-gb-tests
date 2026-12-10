; CRC-16/CCITT-FALSE, init FFFF, polynomial 1021, MSB first.
; HL advances over B bytes. DE returns the CRC in display order.
CRC16:
    ld de,$ffff
.byte:
    ld a,[hli]
    xor d
    ld d,a
    ld c,8
.bit:
    sla e
    rl d
    jr nc,.next
    ld a,d
    xor $10
    ld d,a
    ld a,e
    xor $21
    ld e,a
.next:
    dec c
    jr nz,.bit
    dec b
    jr nz,.byte
    ret
