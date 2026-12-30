; ============================================================================
;  Game over: his score in big figures. And the cheat, for testing: type TEST on the title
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
        lda #9
        jsr print
        lda newbest
        beq +
        lda #10
        jmp print
+       rts
bscols  !byte 1,7,7,3,3,5,4,2

cheatkeys                       ; T, E, S, T one after another
        ldx cheatp
        lda in_keys
        and cheatseq,x
        beq +
        inx
        stx cheatp
        cpx #4
        bne +
        lda #0
        sta cheatp
        lda cheat
        eor #1
        sta cheat
        lda #7
        jsr sfx1
; "cheat on", or a blank line
showcheat
        lda #15
        jsr clear_row
        lda cheat
        beq +
        lda #8
        jmp print
+       rts
cheatseq !byte $80,$40,$20,$80
; 3 x 5 figures, a row of each at a time, lowest bit on the left
bigfont !byte 7,2,7,7,5,7,7,7,7,7
        !byte 5,3,4,4,5,1,1,4,5,5
        !byte 5,2,7,6,7,7,7,4,7,7
        !byte 5,2,1,4,4,4,5,2,5,4
        !byte 7,7,7,7,4,7,7,2,7,7
