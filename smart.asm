; ============================================================================
;  Smart bombs. The right mouse button (or joystick 1 up) calls in a dark plane, which
;  drops one in the middle: everything in the sky is hit once.
; ============================================================================
SMB     = NX+4                  ; its place among the sprites
smart   lda bombT               ; five seconds between them
        beq +
        dec bombT
        bne +
        jsr bombicon
+       lda in_bomb
        beq +
        ldx bombOld
        bne +
        ldx mode
        dex
        bne +
        ldx bombT
        bne +
        ldx bombs
        beq +
        dec bombs
        ldx #250
        stx bombT
        inc smreq
        jsr hudbombs
        lda in_bomb
+       sta bombOld
        ldx flT                 ; the flash fades
        beq smfall
        dec flT
        lda bossOn
        cmp #5
        beq smfall              ; (she has flashes of her own)
        lda flcol-1,x
        sta skytop+1
        bne +
        lda bossOn              ; back to the city's sky, or the black one in a fight
        beq ++
        bmi ++
        lda #0
        beq +
++      lda citysky
+       sta skycol+1
smfall  lda sbS
        beq smx
        ldx #SMB
        jsr street
        lda sbS
        cmp #1
        bne smboom
        inc sbV                 ; falling faster and faster
        lda sbV
        lsr
        lsr
        clc
        adc #1
        adc apy+SMB
        sta apy+SMB
        sta key+SMB
        cmp #SMARTY
        bcc smx
        inc sbS                 ; bang!
        lda #2
        sta ast+SMB
        lda #0
        sta atim+SMB
        lda #7
        sta apcol+SMB
        lda #9
        sta flT
        ldx #NX-1
-       lda ast,x
        cmp #1
        bne +
        stx xsave
        jsr hitone
        ldx xsave
+       dex
        bpl -
        jsr scsmart
        lda #SMB                ; (the big explosion is drawn by build_sky)
        sta bigal
        lda #13
        jmp sfx2
smboom  inc atim+SMB
        lda atim+SMB
        cmp #24
        bcc +
        lda #0
        sta sbS
        sta ast+SMB
        lda #$ff
        sta key+SMB
smx     rts
+       lsr
        lsr
        clc
        adc #SPR_BOOM
        sta apic+SMB
        rts
flcol   !byte 0,9,2,8,10,7,7,1,1

hudbombs                        ; the panel: how many, and is one ready?
        lda #27
        sta SCREEN+24*40+24
        lda bombs
        ora #48
        sta SCREEN+24*40+25
; the bomb in the panel is red until the next one is ready
bombicon
        lda #7
        ldx bombT
        beq +
        lda #2
+       sta COLRAM+24*40+24
        rts

street                          ; X = something in the air: it moves with the street
        ldy #0
        lda camd
        bpl +
        dey
+       sty t0
        lda apxl,x
        sec
        sbc camd
        sta apxl,x
        lda apxh,x
        sbc t0
        and #3
        sta apxh,x
        rts
