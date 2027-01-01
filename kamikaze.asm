; ============================================================================
;  The kamikaze, from wave 6: one, then one more in each wave after that. It comes down, hangs over
;  him and works itself up. That is when its scream is being made (see speech.asm), so it waits for
;  that: when it is ready it screams, stops dead, and dives at the place where he is.
;  It is alien type 4. angA: 0-127 hanging about, $80 up diving.
; ============================================================================
KAMWAVE = 6
saydie  !byte 0                 ; it would like to scream
iskamik ldy wave                ; isbomber asks. Carry set: yes, and A = 4. Keeps X
        cpy #KAMWAVE
        bcc +
        pha
        tya                     ; every eighth ship to come, if there are few enough to come
        sbc #KAMWAVE-1
        asl
        asl
        asl
        cmp toSpawn
        bcc ++
        lda toSpawn
        and #7
        cmp #3
        bne ++
        pla
        lda #0
        sta angA,x
        lda #4                  ; (carry is set)
        rts
++      pla
        clc
+       rts

kamik   ldy #0                  ; Y,A = speed across
        lda angA,x
        bmi kdive
        lda tick
        lsr
        bcs +
        inc angA,x
+       lda #3
        sta saydie
        lda apy,x               ; down to its place
        cmp #36
        lda #0
        bcs +
        lda #80
+       sta avyl,x
        lda apxl,x              ; keep above him
        cmp plx_lo
        lda apxh,x
        sbc plx_hi
        lda #112
        bcc +
        lda #256-112
        dey
+       sta avxl,x
        tya
        sta avxh,x
        lda mode
        cmp #1
        bne kpic
        lda angA,x
        cmp #30
        bcc kpic
        cmp #126                ; it has waited long enough: no scream, then
        bcs +
        lda alive               ; (the voice is hard work: not with a sky full)
        cmp #7
        bcs kpic
        lda spwas
        cmp #DIE
        bne kpic
        lda spst
        cmp #2
        bne kpic
+       lda #$80
        sta angA,x
        stx xsave
        jsr speak               ; (or a taunt, if one was ready instead)
        lda #16
        jsr sfx2
        ldx xsave
        lda #0
        tay
        sta avxl,x
        sta avxh,x
        beq kpic
kdive   inc angA,x
        cmp #$80+12
        bcc kpic
        bne +
        lda plx_lo              ; now! He is this far away: be there in 32 frames
        sec
        sbc apxl,x
        sta avxl,x
        lda plx_hi
        sbc apxh,x
        asl avxl,x
        rol
        sta avxh,x
        lda #200
        sec
        sbc apy,x
        asl
        sta avyl,x
        tya
        rol
        sta avyh,x
+       lda apy,x
        cmp #166
        bcs kbang
kpic    lda #60                 ; (it does not shoot)
        sta atim,x
        lda #SPR_KAMIK
        sta apic,x
        lda tick
        and #4
        ora aflash,x
        beq +
        lda #5
+       clc
        adc #2                  ; red and yellow
        sta apcol,x
        jmp amove
kbang   lda #0
        sta ast,x
        lda #$ff
        sta key,x
        lda apxl,x
        ldy apxh,x
        jsr boomat
        lda apxl,x
        jsr nearhit
        jmp anext

nearhit eor #$ff                ; something has come down at A. Is he there, and not in the middle
        sec                     ; of a dive? Keeps X
        adc plx_lo
        clc
        adc #16
        cmp #33
        bcs +
        lda safe
        bne +
        jmp hurt
+       rts
