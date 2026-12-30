; ============================================================================
;  What the main program needs to know about the mothership (see boss.asm)
; ============================================================================
; bossOn: 0 no, $80 = this wave is one, 1 coming down, 2 pods, 3 doors opening, 4 core, 5 end
isboss  lda #0                  ; next_wave asks: is it a boss's turn?
        sta bossOn
        lda wave
        cmp #BOSS_WAVE
        bcc ibx
        sbc #BOSS_WAVE
-       beq +
        sbc #BOSS_EVERY         ; (carry stays set until it goes below)
        bcs -
ibx     rts
+       lda #$80
        sta bossOn
        lda #0
        sta toSpawn
        sta jetT
        rts

waveover                        ; no aliens left. End of the wave, or enter the boss
        lda bossOn
        beq +
        bpl ++
        jsr unpack
        jmp BOSSRUN
++      jmp BOSSRUN+6
+       lda toSpawn
        ora alive
        bne +
        jmp next_wave
+       rts

flyers  lda bossOn              ; whoever is up there moves
        beq +
        bmi +
        jmp BOSSRUN+3
+       jmp aliens

bossoff lda bossOn              ; back to the title in the middle of a fight
        beq ++
        bmi +
        jsr BOSSRUN+9
        lda #1
        sta cbuild
+       lda #0
        sta bossOn
++      rts

unpack  lda #<PACKED            ; see pack.py
        sta src
        lda #>PACKED
        sta src+1
        lda #<BOSSRUN
        sta dst
        lda #>BOSSRUN
        sta dst+1
uploop  ldy #0
        lda (src),y
        beq updone
        inc src
        bne +
        inc src+1
+       tax
        bmi +
-       lda (src),y             ; X bytes as they are
        sta (dst),y
        iny
        dex
        bne -
        tya
        jsr upsrc
        bcc updst               ; (always)
+       lda (src),y             ; X-125 bytes seen before
        sta t0
        lda dst
        clc
        sbc t0
        sta bgp
        lda dst+1
        sbc #0
        sta bgp+1
        txa
        sec
        sbc #125
        tax
-       lda (bgp),y
        sta (dst),y
        iny
        dex
        bne -
        lda #1
        jsr upsrc
updst   tya
        clc
        adc dst
        sta dst
        bcc uploop
        inc dst+1
        bne uploop
upsrc   clc
        adc src
        sta src
        bcc updone
        inc src+1
        clc
updone  rts

; ---- the city's top row shows only the far skyline, so one line of characters does for it:
;      A = camera position -> Y = where in it column 0 starts
rowzk   sta rzs+1
        clc
        adc #3
        lsr
        lsr
        sta rzb+1
        asl
        asl
rzb     adc #0
        sec
rzs     sbc #0
        tay
        rts
row0bg  lda newA                ; the character at column t1 of that row
        jsr rowzk
        sty bgp
        lda t1
        asl
        asl
        adc bgp
        tax
        lda ROW0,x
        rts
snapbg  lda rowlo,y             ; ...or of any row during a fight, when the city is still
        clc
        adc t1
        sta bgp
        lda rowhi,y
        adc #>(SNAP-SCREEN-640)
        sta bgp+1
        ldy #0
        lda (bgp),y
        rts
cityrow0                        ; work it out
        ldy #171
-       ldx FARMID,y
        lda COMB,x
        bne +
        jsr citychar
+       sta ROW0,y
        dey
        cpy #$ff
        bne -
        inc cgr
        rts
dots0   !byte $e0,$70,$38,$1c,$0e,$07,$03,$01
dots1   !byte 0,0,0,0,0,0,$80,$c0
segy    !byte 67,109,151
segv    !byte 66,108,150
sege    !byte 0,2,6             ; where in the event list to begin
beamcol !byte 1,7,1,10,1,7,10,2,2,2
