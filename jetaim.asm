; ---- the red ships' beam and the falling shield
canhit                          ; carry set if ship X could hit the shield. t0 = sideways
        lda apy+SHD             ; distance, Y = 1 if to the left, shh = height
        sec
        sbc apy,x
        bcc chno
        cmp #16
        bcc chno
        adc #13                 ; (it falls a little before the shot)
        sta shh
        lda apy,x
        cmp #48
        bcc chno
        ldy #0
        lda apxl+SHD
        sec
        sbc apxl,x
        sta t0
        lda apxh+SHD
        sbc apxh,x
        and #3
        beq +
        cmp #3
        bne chno
        iny
        lda #0
        sec
        sbc t0
        beq chno
        sta t0
+       lda shh
        sec
        sbc #6
        cmp t0                  ; carry set if not too shallow
        rts
chno    clc
        rts

project                         ; where the line through the shield meets the street:
        ldx #8                  ; gun position +- slope * height / 256
        lda mabs
        sta t2
        lda #0
-       lsr t2
        bcc +
        clc
        adc shfull
+       ror
        dex
        bne -
        sta t2
        ldx beamer
        lda apxl,x
        clc
        adc #12
        sta bhxl
        lda apxh,x
        adc #0
        sta bhxh
        cpy #0
        bne +
        lda bhxl
        clc
        adc t2
        sta bhxl
        bcc ++
        inc bhxh
++      rts
+       lda bhxl
        sec
        sbc t2
        sta bhxl
        bcs +
        dec bhxh
+       rts

caught                          ; he has shot it: a shield is his
        lda scS
        cmp #1
        bne +
        ldx #2                  ; it was a scuttler
        jsr add_score
        ldx #SHD
        jmp shlost
+       jsr shgone
        ldx #lives              ; one more of whichever it is
        lda shK
        beq +
        ldx #bombs
+       lda $00,x
        cmp #5
        bcs +
        inc $00,x
+       lda #1
        sta flareT
        lda #7
        jsr sfx1
        ldx #0
        jsr hud
        ldx #2
        jmp add_score

jetvl   !byte 7,<-7
jetvh   !byte 0,>-7


dropic  !byte SPRBASE+181,SPR_CHUTE
dropcol !byte 3,10
jetpic  !byte SPRBASE+32,SPRBASE+34,SPRBASE+58, SPRBASE+60,SPRBASE+169,SPRBASE+177

