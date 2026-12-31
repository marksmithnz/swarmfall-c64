; ============================================================================
;  The scuttlers. (See also rubble.asm)
;  This lives among the sprites, where 25 pictures of the laser used to be.
; ============================================================================
; ---- SCUTTLERS. A pod drops out of the sky, faster than any bomb, opens up, and runs at him,
;      beeping quicker and higher the nearer it gets. In the sky it borrows the place of the
;      thing that hangs from the plane's parachute, so there is never one of each. On the
;      street it has sprite 7, and the blasts make do with 6.
SCSPEED = 1                     ; and a half: he runs at 2
SCFALL  = 4                     ; dots a frame, coming down
SCOPEN  = 16                    ; frames it takes to open...
SCWAIT  = 13                    ; ...after lying there this long (a quarter of a second)
SCREACH = 11                    ; how close it has to get
SCLIFE  = 150                   ; in half frames: six seconds and it goes off by itself
SCLAND  = 160                   ; last height at which the sky can show it
!addr {
scS     = $0382                 ; 0 none, 1 falling, 2 opening, 3 running
scT     = $0383
scXl    = $0384
scXh    = $0385
scN     = $0386                 ; how many are still to come
scW     = $0387                 ; when the next one does
scL     = $0388                 ; how long it has left
scB     = $0389                 ; until the next beep
scF     = $038a                 ; its light is on
scD     = $038b                 ; 0 running right, $ff left
scaim   = $038c                 ; bit 7: it is under the gun sight
scPl    = $038d                 ; where a pod broke off the mothership
scPh    = $038e                 ; ($ff = none has)
}
scwave  ldx #0                  ; a new wave: 1 in wave 4, 2 in 5, then 3. None with a mothership
        lda #$ff
        sta scPh
        lda bossOn
        bne +
        lda wave
        sec
        sbc #SCWAVE-1
        bcc +
        tax
        cpx #4
        bcc +
        ldx #3
+       stx scN
        jsr random
        ora #$80
        sta scW
scx     rts

scuttle lda scS
        beq +
        jmp scgo
+
        lda mode                ; ---- time for another?
        cmp #1
        bne scx
        lda scN
        beq scx
        lda ast+SHD
        bne scx
        lda bossOn
        beq +
        lda scPh                ; (from the mothership, only when a pod has gone)
        bmi scx
        bpl ++
+       lda wavesOn
        beq scx
        lda tick
        lsr
        bcs scx
++      dec scW
        bne scx
        dec scN
        jsr random
        ora #$60
        sta scW
        ldx #SHD
        lda #40
        sta apy,x
        lda #0
        sta apxh,x
        jsr random              ; anywhere but the edges
        cmp #40
        bcs +
        adc #80
+       sta apxl,x
        lda scPh
        bmi +
        sta apxh,x
        lda scPl
        sta apxl,x
        lda #100
        sta apy,x
+       lda #1
        sta ast,x
        sta ahp,x
        sta scS
        lda #0
        sta aflash,x
        lda #SPR_SCUT
        sta apic,x
        lda #2
        sta apcol,x
        lda #16                 ; a whistle
        jmp sfx2

scfall  ldx #SHD                ; ---- falling (from jets: this is the shield's place)
        jsr street
        lda apy,x
        clc
        adc #SCFALL
        sta apy,x
        sta key,x
        cmp #SCLAND
        bcs +
        rts
+       lda apxl,x              ; down
        sta scXl
        lda apxh,x
        sta scXh
        jsr shgone
        lda #2
        sta scS
        lda #SCOPEN+SCWAIT
        sta scT
        lda #SCLIFE
        sta scL
        lda #1
        sta scB
        lda scXl
        ldy scXh
        jsr rubgo
        lda #11                 ; a thump
        jmp sfx1

scz     rts
scgo    cmp #1
        beq scz
        lda mode
        cmp #1
        beq +
        jmp scoff
+       lda scXl                ; ---- on the street
        ldy scXh
        jsr withcam
        sta scXl
        sty scXh
        lda scS
        cmp #3
        beq +
        dec scT                 ; opening up
        bne scz
        inc scS
+       lda tick
        lsr
        bcs +
        dec scL
        bne +
        jmp scboom
+       ldy #0                  ; how far away is he, and which way?
        lda plx_lo
        sec
        sbc scXl
        sta t0
        lda plx_hi
        sbc scXh
        bpl +
        dey
        eor #$ff
        tax
        lda t0
        eor #$ff
        adc #1                  ; (carry is clear)
        sta t0
        txa
        adc #0
+       beq +
        lda #$ff                ; (far is far)
        sta t0
+       lda t0
        cmp #60                 ; it cannot turn round at once: so he can roll past it
        bcc +
        sty scD
+       cmp #SCREACH
        bcs +
        lda safe
        bne +
        jsr scboom              ; got him
        jmp hurt
+       lda tick                ; (carry: the half, every other time)
        lsr
        lda scD
        bmi +
        lda scXl
        adc #SCSPEED
        sta scXl
        bcc ++
        inc scXh
        bcs ++
+       lda scXl
        sbc #SCSPEED
        sta scXl
        bcs ++
        dec scXh
++      dec scB                 ; ---- beep
        bne scy
        lda scF
        eor #1
        sta scF
        lda t0
        lsr
        lsr
        lsr
        sta t1
        clc
        adc #6
        sta scB
        lda #$7e                ; higher, too
        sec
        sbc t1
        sbc t1
        sta fx_fh+15
        lda scF
        beq scy
        lda #15
        jmp sfx2
scboom  lda scXl
        sta blxl+1
        ldy scXh
        sty blxh+1
        jsr rubgo
        lda #1
        sta blT+1
        lda #2
        jsr sfx1
scoff   lda #0
        sta scS
scy     rts

scsmart lda scS                 ; ---- a smart bomb gets it as well
        cmp #2
        bcc scy
scshot  jsr scboom              ; ---- he has shot it
        ldx #2
        jmp add_score

sclook  lda #0                  ; ---- is it under the sight? (bit 7 of scaim)
        sta scaim
        lda scS
        cmp #2
        bcc scy
        lda sy
        cmp #200
        bcc scy
        lda sx_lo               ; sight - its middle + 15: 0 to 30
        sec
        sbc scXl
        sta t0
        lda sx_hi
        sbc scXh
        sta t1
        lda t0
        clc
        adc #3
        sta t0
        lda t1
        adc #0
        bne scy
        lda t0
        cmp #31
        ror scaim
        lda scaim
        eor #$80
        sta scaim
        rts

scpod   lda bossOn              ; ---- ship X is destroyed. If it was part of the mothership...
        beq +
        lda apxl,x
        sta scPl
        lda apxh,x
        sta scPh
        lda #1
        sta scW
        lda scN
        cmp #3
        bcs +
        inc scN
+       lda #2
        sta ast,x
        rts

; ---- after build_street: what to show in sprites 6 and 7
scshow  lda scS
        cmp #2
        bcs +
        jmp rshow
+       ldy #SPR_SCUT+1
        lda scS
        lsr                     ; (3: carry)
        bcs ++
        lda scT                 ; still shut?
        cmp #SCOPEN+1
        bcc +
        dey
        bne +
++      lda tick
        lsr
        lsr
        lsr
        lda #SPR_SCUT+2
        adc #0
        tay
+       sty bsp+7
        ldy #2                  ; red, and white when it beeps
        lda scF
        beq +
        dey
+       sty bsc+7
        lda scXl
        sta bsx+7
        lda #LEG_Y
        sta bsy+7
        lda bsen
        ora #$80
        sta bsen
        lda bsmsb
        asl
        sta bsmsb
        lda scXh
        lsr
        ror bsmsb
        lda bsbig
        and #$7f
        sta bsbig
        lda bsmc
        ora #$80
        sta bsmc
        jmp rshow
