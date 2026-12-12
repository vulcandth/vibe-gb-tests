; Only WX00, WX01 and WX02 have photographed STAT readings. The CPU
; cannot see the block or the edge bar. Both need a separate LCD check.
Report:
    ld de,MeasuredModes
    ld hl,wModes
    ld b,MeasuredEnd-MeasuredModes
.next:
    ld a,[de]
    inc de
    cp [hl]
    jr nz,.fail
    inc hl
    dec b
    jr nz,.next
    xor a
    ld hl,Passed
    jr .result
.fail:
    ld a,1
    ld hl,Failed
.result:
    ld [wFailed],a
    jp SendString

MeasuredModes:
    db 3,3,3,0 ; WX00, move left
    db 3,3,3,0 ; WX01, on-screen control
    db 3,0,0,0 ; WX02, off-screen control
MeasuredEnd:
    ASSERT MeasuredEnd-MeasuredModes == SAMPLES*CASES
Passed:
    db "PASS TIME WX",10,0
Failed:
    db "FAIL TIME WX",10,0
PassCaption:
    db "TIME PASS",0
FailCaption:
    db "TIME FAIL",0
