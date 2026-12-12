; Silver. End DMA during the scan of slots 16 and 17. Keep the old
; and incoming lists identical so only access to the list changes.
SECTION "Scan resume", ROM0
ScanTest:
    dw ScanTitle,ScanLabels,ScanInit,ScanPrepare,ScanLive
    db 19,0,1
ScanTitle: db "SCAN 01",0
ScanLabels: db "CTRL",0,"294",0,"298",0,"302",0,"306",0,"310",0
ScanPhases:
    phase 302,2
    FOR t,294,311,4
        phase t,2
    ENDR
ScanInit:
    ld a,$7e
    ld [$8000+24*16+14],a
    ld [$8000+25*16+14],a
    ret
ScanPrepare:
    ld a,[wTarget]
    sub 2
    ldh [LYC],a
    add 11
    FOR base, 0, 2
        IF base
            ld hl,wNew+16*4
        ELSE
            ld hl,wOld+16*4
        ENDC
        FOR x, 0, 2
            ld [hli],a
            ld [hl],8+8*x
            inc hl
            ld [hl],24+x
            inc hl
            ld [hl],3
            inc hl
        ENDR
    ENDR
    ld hl,ScanPhases
    jp Phase
ScanLive:
    ; Also show the original line above the control.
    ld a,3
    ld [wCase],a
    ld a,19
    call RepeatTrial
    FOR i,CASES
        ld a,i
        ld [wCase],a
        FOR offset, 2
            ld a,36+16*i+8*offset
            call RepeatTrial
        ENDR
    ENDR
    ret
