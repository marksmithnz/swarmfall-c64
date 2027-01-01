; ============================================================================
;  The bomber, from wave 5. One in a wave, and two from wave 9. It dives out of the top border,
;  lays a line of bombs along the street and climbs out on the other side. Then it turns
;  round and comes back, until somebody shoots it down.
;  It is alien type 3. angA is how far along its dive it is: 0-127, then a rest until 176
; ============================================================================
BOMBWAVE = 5
BOMBSPD  = 3*64                 ; across: 3 dots a frame
BOMBTOP  = 24
isbomber                        ; spawn asks: A = the type it had in mind. Keeps X
        ldy bossOn
        bne ++
        ldy wave
        cpy #BOMBWAVE
        bcc ++
        jsr iskamik
        bcs ++
        ldy toSpawn
        cpy #6
        beq +
        cpy #16
        bne ++
        ldy wave
        cpy #BOMBWAVE+4
        bcc ++
+       lda #0
        sta angA,x
        lda #3
++      rts

bomber  beq +                   ; (type 3: Z is set)
        jmp kamik
+       inc angA,x
        ldy angA,x
        bpl +
        lda #0                  ; out of sight, and out of reach
        sta apy,x
        lda #$ff
        sta key,x
        cpy #176
        bcc ++
        lda #0
        sta angA,x
++      jmp anext
+       dey
        bne +
        lda angB,x              ; a new dive, from the other side
        eor #$80
        sta angB,x
        pha
        lda #0
        sta axl,x
        pla
        ldy #$fa                ; (-24 * 64)
        asl
        bcc ++
        ldy #>(352*64)
++      tya
        sta axh,x
        lda #16                 ; the scuttlers' whistle
        jsr sfx2
        ldy angA,x
        dey
+       lda sinBl,y             ; height: two and a half sine waves of 44 dots
        asl
        sta t0
        lda sinBh,y
        rol
        sta t1
        lda sinBh,y
        lsr
        sta t2
        lda sinBl,y
        ror
        clc
        adc t0
        sta ayl,x
        lda t2
        adc t1
        clc
        adc #>(BOMBTOP*64)
        sta ayh,x
        lda #<BOMBSPD
        ldy #>BOMBSPD
        asl angB,x              ; (its top bit, and back again)
        ror angB,x
        bpl +
        lda #<(65536-BOMBSPD)
        ldy #>(65536-BOMBSPD)
+       sta avxl,x
        tya
        sta avxh,x
        lda #0
        sta avyl,x
        sta avyh,x
        lda #60                 ; (it does not fire like the others)
        sta atim,x
        lda angA,x              ; its picture: doors open?
        sec
        sbc #28
        cmp #76
        lda #SPR_BOMBER3
        bcc +
        lda tick
        lsr
        lsr
        lsr
        and #1
        clc
        adc #SPR_BOMBER         ; its lights flash
+       sta apic,x
        lda aflash,x
        and #4
        beq +
        lda #1
        bne ++
+       lda #8
++      sta apcol,x
        lda mode
        cmp #1
        bne +
        lda angA,x
        sbc #32                 ; (carry is set) five bombs
        cmp #65
        bcs +
        and #15
        bne +
        jsr dropb
+       jmp amove
