; ---- the title: draw a row of the logo's characters (see title1.asm)
lgdraw  ldy #<LOGOU           ; carry: half a character to the left
        lda #>LOGOU
        bcc +
        ldy #<LOGOS
        lda #>LOGOS
+       sta lgsrc+2
        txa                     ; line 0, 8, 16, 24 -> row * 40
        asl
        asl
        adc t5
        sta t3
        tya
        clc
        adc t3
        sta lgsrc+1             ; (none of these cross a page)
        lda t3
        clc
        adc #<(SCREEN+2*40)
        sta lgdst+1
        ldy t2
        ldx #0
lgcell  lda #64
        cpy #40
        bcs lgdst
lgsrc   lda LOGOU,y
lgdst   sta SCREEN+2*40,x
        iny
        inx
        cpx #40
        bne lgcell
lgsame  lda t5
        clc
        adc #8
        tax
        cpx #32
        beq +
        jmp lgrow
+       jmp lgbars
