; ============================================================================
;  Shots that hit the shield over one of the mothership's pods, and come back
; ============================================================================
ping    lda #6                  ; he has hit a shield: X = the pod
        sta aflash,x
        lda #10
        jsr sfx1
        jsr random
        cmp #86                 ; one in three comes back at him
        bcs pret
        lda rbT                 ; (one at a time, and it borrows the plane's place)
        ora jetOn
        bne pret
; ---- it comes back as a line like his own, at the place where he is standing now, and takes
;      BOLTT frames to get there. So keep moving!
        lda apxl,x              ; from the pod
        sta rbx+1
        lda apxh,x
        sta rbx+2
        lda apy,x
        sta rby+1
        lda trdx_lo             ; (his own shot is still on its way)
        pha
        lda trdy
        pha
        lda #SHOULDER-10        ; how far down, and how far across
        sec
        sbc apy,x
        sta rbdy
        lsr
        lsr
        sta trdy
        lda plx_lo
        sec
        sbc apxl,x
        sta rbdx
        sta trdx_lo
        lda plx_hi
        sbc apxh,x
        sta rbdx+1
        lsr
        ror trdx_lo
        lsr
        ror trdx_lo
        ldy #0
        sty rbdy+1
        ldy #4                  ; a sixteenth of that is a step
-       asl rbdx
        rol rbdx+1
        asl rbdy
        rol rbdy+1
        dey
        bne -
        lda #SPR_TRACER         ; draw it
        jsr drawin
        pla
        sta trdy
        pla
        sta trdx_lo
        lda #BOLTT
        sta rbT
pret    rts
BOLTT   = 16                    ; (goes with the four shifts above: 8 needs three, 32 needs five)
rbT     !byte 0                 ; a shot on its way back: frames to go,
rbx     !byte 0,0,0             ; place (in 256ths of a dot)
rby     !byte 0,0
rbdx    !byte 0,0               ; and steps
rbdy    !byte 0,0

boltx   rts
boltstep                        ; once a frame
        lda rbT
        beq boltx
        dec rbT
        beq bolthit
        clc
        lda rbx
        adc rbdx
        sta rbx
        lda rbx+1
        adc rbdx+1
        sta rbx+1
        tay
        lda rbdx+1
        ora #$7f
        bmi +
        lda #0
+       adc rbx+2
        sta rbx+2
        tax
        clc
        lda rby
        adc rbdy
        sta rby
        lda rby+1
        adc rbdy+1
        sta rby+1
        cmp #166
        bcs +
        sta apy+JETS            ; in the sky: one of the aliens' sprites
        sta key+JETS
        sty apxl+JETS
        stx apxh+JETS
        lda #7
        sta apcol+JETS
        lda #SPR_TRACER
        sta apic+JETS
        rts
+       adc #9                  ; below that they are not to be had: the one of his own shot
        sta try_
        tya
        clc
        adc #12
        sta trx_lo
        txa
        adc #0
        sta trx_hi
        lda #0
        sta trdx_lo
        sta trdx_hi
        sta trdy
        lda #2
        sta trT
        lda #SPR_TRACER
        sta trsp
boltoff lda #$ff
        sta key+JETS
        rts
bolthit jsr boltoff
        lda rbx+1               ; sparks
        ldy rbx+2
        jsr rubgo
        lda safe                ; is he still there, and not in the middle of a dive?
        bne +
        lda plx_lo
        sec
        sbc rbx+1
        clc
        adc #13
        cmp #27
        bcs +
        jmp hurt
+       rts
