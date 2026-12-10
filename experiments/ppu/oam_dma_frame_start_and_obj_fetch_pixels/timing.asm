SECTION "Timed code", ROMX, BANK[1]
; LYC 152 -> visible row 0 and LYC 153 -> visible row 1. The write
; moves one M-cycle per point; the first STAT read stays at a fixed time.
DEF SAMPLE_AT EQU 114+151
EdgeTable:
    FOR i,N
        dw Edge{d:i}
    ENDR
    FOR i,N
Edge{d:i}:
        REPT 51+i
            nop
        ENDR
        ldh [DMA],a
        REPT SAMPLE_AT-(51+i)-3
            nop
        ENDR
        jp Sample ; branch duration is shared with the control below
    ENDR
ControlTiming:
    REPT SAMPLE_AT
        nop
    ENDR
    jp Sample
Sample:
    ld h,d
    ld l,e
    jp hl
    REPT 3
        nop
    ENDR
SkewEnd:
    ld hl,hReads
    REPT READS
        ldh a,[c]
        ld [hli],a
    ENDR
    reti

; Aligned code paths make the control differ only in the write destination.
MACRO word_trial
    REPT 15
        nop
    ENDR
    ldh [\1],a
    REPT 165
        nop
    ENDR
    reti
ENDM
WordDma:
    word_trial DMA
WordControl:
    word_trial $ff90
