; ============================================================================
;  The panel, in the bottom border: score, best score, smart bombs, wave and shields.
;
;  The border opens because the picture is made 24 rows high after the line where 24 rows would
;  end and before the one where 25 do, so the VIC never sees the end (see irqframe). It has no
;  characters to show there, only sprites: eight of them, side by side. The labels are drawn by
;  gfx.py. The figures are the game's own characters, copied in at double height.
;  hud and its friends only write down what the panel should say, in want. Once a frame, panel looks
;  for one place where that is not what it does say (have), and draws it. So a kill costs a
;  few hundred cycles, not a few thousand, and the figures roll like a counter.
; ============================================================================
PANSPR  = SPR_PANEL             ; the eight sprites
PANMEM  = $4000+PANSPR*64
!if <PANMEM != 0 { !error "the panel's sprites must start on a page" }
; (their X positions are in panirq)
; places: 0-5 score, 6-11 best, 12 bombs, 15-16 wave, 18-22 shields
want    !fill 24,32
have    !fill 24,255
pscan   !byte 0
panlo   !for .p,0,1 { !for .n,0,11 { !byte (.n/3)*64+(.n%3)+21 } }

hud     lda wave
        jsr todec
        stx want+15
        sta want+16
        jsr hudbombs
        ldx #5                  ; a badge for each shield
-       lda #0
        cpx lives
        beq +
        bcc +
        lda #32
+       sta want+17,x
        dex
        bne -
        ldy #0                  ; both scores
-       lda score,x
        jsr hexhi
        sta want,y
        lda score,x
        jsr hexlo
        sta want+1,y
        lda hiscore,x
        jsr hexhi
        sta want+6,y
        lda hiscore,x
        jsr hexlo
        sta want+7,y
        iny
        iny
        inx
        cpx #3
        bne -
        lda cheat               ; no best score for cheats
        beq +
        ldx #5
-       lda cheatx,x
        sta want+6,x
        dex
        bpl -
+       rts
cheatx  !text "cheat "
hudbombs                        ; how many, and is one ready? Red until it is
        lda bombs
        ora #48
        sta want+12
bombicon
        lda #7
        ldx bombT
        beq +
        lda #2
+       sta panbomb+1
        rts

panel   ldx pscan               ; once a frame: look at four places
        ldy #4
-       inx
        cpx #24
        bcc +
        ldx #0
+       lda want,x
        cmp have,x
        bne pdraw
        dey
        bne -
        stx pscan
        rts
pdraw   stx pscan
        sta have,x
        ldy #0
        sty src+1
        asl
        rol src+1
        asl
        rol src+1
        asl
        rol src+1
        sta src
        lda src+1
        ora #>CHARSET
        sta src+1
        lda panlo,x
        sta dst
        cpx #12
        lda #>PANMEM
        adc #0
        sta dst+1
-       sty t0                  ; seven rows, each of them twice
        lda (src),y
        ldy #0
        sta (dst),y
        ldy #3
        sta (dst),y
        lda dst
        clc
        adc #6
        sta dst
        ldy t0
        iny
        cpy #7
        bne -
        rts

; ---- from the interrupt at the end of line 250. Heights first, as the VIC compares them on line 255
panirq  lda #255
        !for .n,0,7 { sta $d001+.n*2 }
        ldx #0
        stx $d01c
        stx $d017
        stx $d01d
        sta $d015
        lda #%11000000
        sta $d010
        lda #<40
        sta $d000+0
        lda #<64
        sta $d000+2
        lda #<112
        sta $d000+4
        lda #<136
        sta $d000+6
        lda #<184
        sta $d000+8
        lda #<232
        sta $d000+10
        lda #<280
        sta $d000+12
        lda #<304
        sta $d000+14
        ldx #PANSPR
        !for .n,0,7 {
        stx SPRPTR+.n
        !if .n < 7 { inx }
        }
        lda #1
        sta $d027
        sta $d028
        lda #3
        sta $d029
        sta $d02a
panbomb lda #7
        sta $d02b
        lda #13
        sta $d02c
        lda #14
        sta $d02d
        sta $d02e
        rts

; ============================================================================
;  Colours of the picture. There used to be a map with a byte for each of its 1000 cells. But
;  each row is all one colour, except for the stars, and those change all the time anyway
; ============================================================================
rowcol  !fill 8,8+1             ; stars and moon
        !fill 3,8+6             ; where the sky changes colour (see citydone)
        !fill 6,8+1
        !fill 7,8               ; the city
        !byte ROADCOL
; A = what the colour of the cell at scr should be. Keeps X and Y
cellbg  lda scr
        sec
        sbc #<(SCREEN+CITYROW*40)
        sta bgc
        lda scr+1
        sbc #>(SCREEN+CITYROW*40)
        bcc cbsky
        beq cbcity              ; (the city is 280 cells: all of these 256, and 24 more)
        lda bgc
        cmp #24
        bcc cbcity
        lda #ROADCOL
        rts
cbcity  lda #8
        rts
cbsky   lda bossOn
        beq +
        bmi +
        lda scr                 ; the mothership has a map
        clc
        adc #<(BOSSCOL-SCREEN)
        sta bgc
        lda scr+1
        adc #>(BOSSCOL-SCREEN)
        sta bgc+1
        lda (bgc),y
        rts
+       lda scr
        sec
        sbc #<(SCREEN+8*40)
        sta bgc
        lda scr+1
        sbc #>(SCREEN+8*40)
        bne +
        lda bgc
        cmp #120
        bcs +
        lda rowcol+8
        rts
+       lda #8+1
        rts

; ---- for cheats: N skips the rest of a wave, or the next stage of the mothership. With SPACE it
;      ends the game, which nothing else will
skipwave
        lda cheat
        and in_skip
        bpl skx
        lda wavesOn
        beq skx
        lda #0
        sta toSpawn
        ldx in_roll             ; N and SPACE: he gives up
        beq +
        jmp fatal
+       ldx #NX-1
-       sta ast,x
        dex
        bpl -
skx     rts
