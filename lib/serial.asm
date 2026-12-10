SendHex:
    push af
    swap a
    call .nibble
    pop af
.nibble:
    and $0f
    add '0'
    cp '9'+1
    jr c,SendByte
    add 'A'-'9'-1

SendByte:
    ldh [$ff01],a
    ld a,$81 ; Start with the normal internal link clock, even without a peer.
    ldh [$ff02],a
.wait:
    ldh a,[$ff02]
    bit 7,a
    jr nz,.wait
    ret
