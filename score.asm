; ============================================================================
;  Game over: his score in big figures.
; ============================================================================
bigscore
        ldx #2                  ; six digits
        ldy #5
-       lda score,x
        and #15
        sta digs,y
        dey
        lda score,x
        lsr
        lsr
        lsr
        lsr
        sta digs,y
        dey
        dex
        bpl -
        ldx #255                ; leave out leading noughts
-       inx
        cpx #5
        beq +
        lda digs,x
        beq -
+       stx bsfirst
        txa                     ; centred: 4 columns each
        asl
        adc #8
        sta bscol
        lda #0
        sta bsfont
        ldx #SCOREROW
bsrow   stx xsave
        jsr rowptrs
        txa                     ; colours roll down it
        asl
        asl
        asl
        sbc frame
        lsr
        lsr
        lsr
        and #7
        tax
        lda bscols,x
        sta t0
        ldy bscol
        ldx bsfirst
bsdig   lda digs,x
        clc
        adc bsfont
        stx t1
        tax
        lda bigfont,x
        ldx #3
-       lsr
        bcc +
        pha
        lda #SOLID
        sta (scr),y
        lda t0
        sta (clr),y
        pla
+       iny
        dex
        bne -
        iny
        ldx t1
        inx
        cpx #6
        bne bsdig
        lda bsfont
        clc
        adc #10
        sta bsfont
        ldx xsave
        inx
        cpx #SCOREROW+5
        bne bsrow
        lda #2
        jsr print
        lda newbest
        beq +
        lda #3
        jmp print
+       rts
bscols  !byte 1,7,7,3,3,5,4,2

; 3 x 5 figures, a row of each at a time, lowest bit on the left
bigfont !byte 7,2,7,7,5,7,7,7,7,7
        !byte 5,3,4,4,5,1,1,4,5,5
        !byte 5,2,7,6,7,7,7,4,7,7
        !byte 5,2,1,4,4,4,5,2,5,4
        !byte 7,7,7,7,4,7,7,2,7,7

; ---- "not fair! cheating!" They notice about one hit in eight
losehit lda cheat
        bne +
        dec lives
-       rts
+       jsr random
        cmp #32
        bcs -
        sta saycheat            ; (0 now and then: then they did not)
        rts
setneed lda saydie              ; run_wave: X = what should be ready to say. Or this, instead
        beq +
        dec saydie
        bpl sndie
+       lda wave                ; a kamikaze still to come in this wave? Then its scream
        cmp #KAMWAVE
        bcc +
        lda wavesOn
        beq +
        lda toSpawn
        cmp #3
        bcc +
sndie   ldx #DIE
        bne ++
+       lda saycheat
        beq ++
        ldx #CHEATING
++      stx spneed
        rts
canspeak                        ; minus if what is ready is a taunt, or this
        lda spwas
        cmp #CHEATING
        bne +
        ldx spst
        cpx #2
        bne +
        ldx #0                  ; (it will be said now)
        stx saycheat
        dex
+       rts
