; ============================================================================
;  Small helpers for things on the street, used by scuttle.asm, rubble.asm and the laser
; ============================================================================
; A, Y = X of something on the street: move it with the camera
withcam sec
        sbc camd
        php
        bit camd
        bmi +
        plp
        bcs ++
        dey
++      rts
+       plp                     ; (camd is negative: 256 too much was taken away)
        bcs +
        rts
+       iny
        rts

; dst = sprite A. wipe also clears it. Keeps X
wipe    jsr wipeptr
        ldy #62
        lda #0
-       sta (dst),y
        dey
        sta (dst),y
        dey
        sta (dst),y
        dey
        bpl -
        rts
wipeptr sta dst+1
        lda #0
        lsr dst+1
        ror
        lsr dst+1
        ror
        sta dst
        lda dst+1
        ora #$40
        sta dst+1
        rts

rubgo   sec                     ; start some: A, Y = X of the blast's sprite. Keeps X
        sbc #12
        sta rXl
        tya
        sbc #0
        sta rXh
        stx xsave
        lda #1
        sta rT
        lda #RUB
        sta rSp
        jsr wipe
        ldx #NBITS-1
-       lda #0
        sta rxl,x
        sta ryl,x
        sta ryh,x
        lda #>(12*32)           ; (the middle)
        sta rxh,x
        lda #<(12*32)
        sta rxl,x
        jsr random
        and #47                 ; (outwards: never straight up)
        sbc #23
        sta rvx,x
        jsr random
        and #63
        adc #56
        sta rvy,x
        dex
        bpl -
        ldx xsave
        rts

