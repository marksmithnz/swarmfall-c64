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


; ============================================================================
;  For the mothership's fight (see extras in boss.asm)
; ============================================================================
shake   jsr random              ; up and down, and from side to side. (Not by any amount:
        and #3                  ; on some lines the interrupts have no time to spare)
        ora #$10
        sta skyreg
        and #1
        asl
        eor #$1b
        sta irqtop+1
        rts

debris  jsr random              ; something comes down on the street
        and #1
        tay
        sty blxh+1
        jsr random
        cpy #1
        bcc +
        and #63
+       ora #24
        sta blxl+1
        jsr rubgo
        lda #1
        sta blT+1
        lda #2
        jmp sfx1

ping    lda #6                  ; he has hit a shield: X = the pod
        sta aflash,x
        lda #10
        jsr sfx1
        jsr random
        cmp #86                 ; one in three comes back at him
        bcs pret
        ldy #NP-1               ; (one at a time)
-       lda pst,y
        cmp #2
        beq pret
        dey
        bpl -
        lda #2
        jsr launch
        ldy #0                  ; it is on its way for some thirty frames, so a step each time
        lda plx_lo              ; it has saved up 256 times the distance is about right
        sec
        sbc apxl,x
        sta t0
        lda plx_hi
        sbc apxh,x
        bcs +
        ldy #$fe
        eor #$ff
        pha
        lda t0
        eor #$ff
        sta t0
        pla
+       beq +
        lda #$ff
        sta t0
+       lda t0
        sta rbinc
        sty rbdir
        lda #128
        sta rbacc
pret    rts
rbacc   !byte 0                 ; a shot on its way back: see ping
rbinc   !byte 0
rbdir   !byte 0

; Steer a shot on its way back. It is one of the lasers the swarm uses, but it slants: it steps
; sideways a column whenever enough has been saved up
boltstep
        ldx #NP-1
-       lda pst,x
        cmp #2
        bne +
        lda #3                  ; slower than theirs: there is time to dive
        sta pvh,x
        lda rbacc
        clc
        adc rbinc
        sta rbacc
        bcc +
        lda pcol,x
        adc rbdir               ; (carry is set: 0 = right, $fe = left)
        sta pcol,x
+       dex
        bpl -
        rts
jolt    ; an earthquake throws his aim about
        jsr random
        and #7
        adc sy                  ; (carry is clear)
        sec
        sbc #4
        sta sy
        jsr random
        lsr
        sei                     ; (the mouse must not come in between)
        lda sx_lo
        bcc +
        adc #3
        sta sx_lo
        bcc ++
        inc sx_hi
        bcs ++
+       sbc #3
        sta sx_lo
        bcs ++
        dec sx_hi
++      cli
        rts
