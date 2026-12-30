; ---- the title: where everything goes this frame (see title1.asm)
logo    lda #100                ; once a frame, when the beam has passed the logo
-       cmp $d012
        bcs -
logocalc
        ldy logoT               ; how far has it slid? The first quarter of a sine wave
        cpy #64
        beq +
        inc logoT
+       inc logoW
        inc logoW
        inc logoC
        lda sinBh,y
        sta t1
        lda sinBl,y
        !for .n,1,3 {
        lsr t1
        ror
        }
        sec
        sbc #<357
        sta t0
        lda t1
        sbc #>357
        sta t1
        ldx #0
lgrow   lda #99                 ; a character row: the ripple on each of its lines
        sta t2
-       txa                     ; (one wave is four times the height of the logo)
        asl
        clc
        adc logoW
        sta t3
        and #127
        tay
        lda sinBh,y
        lsr
        bit t3
        bpl +
        eor #$ff
        clc
        adc #1
+       clc
        adc #5
        sta LFINE,x
        cmp t2
        bcs +
        sta t2                  ; the least of them
+       inx
        txa
        and #7
        bne -
        lda t0                  ; the characters take care of that, in steps of 4 pixels
        clc
        adc t2
        sta t3
        lda t1
        adc #0
        sta t4
        lda t3
        and #3
        sec
        sbc t2
        sta t2                  ; and the hardware of the rest
-       dex
        lda LFINE,x
        clc
        adc t2
        cmp #8
        bcc +
        lda #7
+       ora #$10
        sta LFINE,x
        txa
        and #7
        bne -
        stx t5
        lsr t4
        ror t3
        lsr t4
        ror t3                  ; (small enough for the sign to look after itself)
        lda #0
        sec
        sbc t3
        cmp #$80
        ror
        sta t2                  ; first column of it to show
        jmp lgcheck             ; (title6.asm)
