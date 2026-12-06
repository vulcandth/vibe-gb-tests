SECTION "Timed code", ROMX, BANK[1]
; After the LYC interrupt the CPU runs a straight-line schedule in ROM.
; CPU stack and samples are in HRAM, DMA source is WRAM. Execution never
; halts during the measured transfer. All offsets here are normal-speed
; M-cycles (4 LCD dots), relative to the first instruction after the vector.
; Keep the sample window fixed while moving the write through the raster.
DEF READ_AT EQU 151
MACRO timing_case
\1:
    REPT \2
        nop
    ENDR
    ldh [rDMA],a
    REPT (\3) - (\2) - 3
        nop
    ENDR
    jp Sample
ENDM

ControlTiming:
    REPT READ_AT
        nop
    ENDR
    jp Sample

TimingTable:
    FOR p, PHASES
        dw Scan{d:p}
    ENDR
    FOR p, PHASES
        dw Carry{d:p}
    ENDR
    FOR p, PHASES
        dw Top{d:p}
    ENDR
    FOR p, PHASES
        timing_case Scan{d:p}, 100+p, READ_AT
        timing_case Carry{d:p}, 18+p*2, READ_AT
        timing_case Top{d:p}, 114+100+p, READ_AT+114
    ENDR
Sample:
    ld h,d
    ld l,e
    jp hl
    REPT 3
        nop
    ENDR
ReadPadEnd:
    ld hl,hReads
    REPT READS
        ldh a,[c]
        ld [hli],a
    ENDR
    ; Leave enough time even for the last transfer to finish before the
    ; foreground reads results in WRAM.
    REPT 165
        nop
    ENDR
    reti
