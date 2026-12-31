; ============================================================================
;  Rubble. It lives among the sprites, where pictures of a splat used to be: that is
;  now done with this too, in red
; ============================================================================
; ---- RUBBLE. A bomb on the street throws up eight bits of road. Each has a place and a speed, in
;      thirty-seconds of a dot. Every step the speed is added to the place, and gravity takes a
;      little from the upward speed, so they rise, slow down and fall: no more than addition.
;      They are drawn as dots in a double-size sprite, by the same means as the laser. There are two
;      sprites. One is on show while the bits are drawn into the other, four in one frame
;      and four in the next, and then they change places.
NBITS   = 8
GRAVITY = 12
RUBLIFE = 60
RUB     = SPR_TRACER+3          ; (an even number)
!addr {
rT      = $034e                 ; 0, or its age
rXl     = $034f                 ; left edge of its sprite
rXh     = $0350
rSp     = $0351                 ; the one on show
rxl     = $0352                 ; the bits: across...
rxh     = rxl+NBITS
ryl     = rxh+NBITS             ; ...height...
ryh     = ryl+NBITS
rvx     = ryh+NBITS             ; ...and speeds
rvy     = rvx+NBITS             ; (to $0381)
}
rubble  lda rT                  ; once a frame
        bne +
        rts
+       inc rT
        cmp #RUBLIFE
        bcc +
        lda #0
        sta rT
        rts
+       lda rXl                 ; it moves with the street
        ldy rXh
        jsr withcam
        sta rXl
        sty rXh
        ldy #4
        sty t5
        lda rT                  ; which half?
        lsr
        lda rSp
        eor #1                  ; the hidden sprite
        bcs +
        jsr wipeptr
        ldx #3
        bne rbit
+       jsr wipe
        ldx #NBITS-1
rbit    lda rvx,x
        clc
        adc rxl,x
        sta rxl,x
        lda rvx,x
        ora #$7f                ; (its sign, stretched to eight bits)
        bmi +
        lda #0
+       adc rxh,x
        sta rxh,x
        lda rvy,x
        clc
        adc ryl,x
        sta ryl,x
        lda rvy,x
        ora #$7f
        bmi +
        lda #0
+       adc ryh,x
        sta ryh,x
        bpl +
        lda #0                  ; back on the road, and there it stays
        sta ryh,x
        sta ryl,x
        sta rvx,x
        sta rvy,x
        beq ++
+       ora ryl,x
        beq ++
        lda rvy,x
        sec
        sbc #GRAVITY
        sta rvy,x
++      lda ryl,x               ; divide by 32: eight times as much, and the high byte
        sta t0
        lda ryh,x
        ldy #3
-       asl t0
        rol
        dey
        bne -
        cmp #21
        bcs rnext               ; off the top
        sta t1
        lda rxl,x
        sta t0
        lda rxh,x
        ldy #3
-       asl t0
        rol
        dey
        bne -
        cmp #24
        bcs rnext
        stx xsave
        tax
        lda #20
        sbc t1                  ; (carry is clear: 1 less)
        tay
        iny
        lda times3,y
        clc
        adc dotbyte,x
        tay
        lda (dst),y
        ora dotbits,x
        sta (dst),y
        ldx xsave
rnext   dex
        dec t5
        beq +
        jmp rbit
+
        lda rT
        lsr
        bcs +
        lda rSp                 ; both halves done: put it on show
        eor #1
        sta rSp
+       rts

; ---- after build_street: put it in sprite 6 or 7
rshow   lda rT
        beq rno
        lda rXh                 ; (off the left-hand side: it cannot be shown)
        and #$fe
        bne rno
        ldx #1                  ; is there a sprite for it? A blast gives way after a moment
        lda scS
        cmp #2
        bcs +
        lda blT+1
        beq rgot
        cmp #9
        bcs rgot
+       dex
        lda bsbig
        and #$40
        bne rno
        lda blT
        beq rgot
        cmp #9
        bcc rno
rgot    lda rSp
        sta bsp+6,x
        lda rT
        lsr
        lsr
        lsr
        lsr
        tay
        lda splatT
        beq +
        iny                     ; red, for him
        iny
        iny
        iny
+       lda rcol,y
        sta bsc+6,x
        lda rXl
        sta bsx+6,x
        lda #199
        sta bsy+6,x
        lda bits+6,x
        ora bsen
        sta bsen
        lda bits+6,x
        ora bsbig
        sta bsbig
        lda notbits+6,x
        and bsmc
        sta bsmc
        lda notbits+6,x
        and bsmsb
        ldy rXh
        beq +
        ora bits+6,x
+       sta bsmsb
        rts
rno     rts
rcol    !byte 7,15,12,11,2,2,10,2
