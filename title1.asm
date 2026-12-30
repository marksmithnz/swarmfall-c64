; ============================================================================
;  The title: SWARMFALL slides in from the left on a sine wave, and goes on rippling, with
;  copper bars rolling through the letters.
;
;  The letters are drawn in the VIC's shared colour $d022, which an interrupt changes on each
;  of the logo's 32 raster lines, together with $d016 to shift each line sideways by 0-7
;  pixels. Bigger movements redraw the characters. That needs every cycle to be accounted
;  for, so on this screen all sprites stay below the logo.
; ============================================================================
LOGOU   = CHARSET+80*8          ; the logo's characters, unpacked (room meant for bombs)
LOGOS   = LOGOU+160             ; and the same, half a character to the left
LFINE   = $0350                 ; for each line: $d016
LCOL    = $0378                 ; and its colour
LOGOY   = 67                    ; the logo's first raster line

logoset ldx #159                ; unpack it: two characters to a byte
-       txa
        lsr
        tay
        lda LOGO,y
        bcc +
        lsr
        lsr
        lsr
        lsr
+       and #15
        ora #64
        sta LOGOU,x
        lda #64
        sta SCREEN+2*40,x
        lda #9
        sta COLRAM+2*40,x
        dex
        cpx #$ff
        bne -
        inx
-       lda LOGOU+1,x           ; left halves of the next one...
        and #5
        asl
        sta t0
        lda LOGOU,x             ; ...beside right halves of this
        lsr
        and #5
        ora t0
        ora #64
        sta LOGOS,x
        inx
        cpx #160
        bne -
        lda #$10
        sta LFINE+32
        lda #7
        sta LCOL+32
        lda #0
        sta logoT
        jmp logocalc

lgbars  ldx #31                 ; the bars roll
-       txa
        clc
        adc logoC
        and #63
        tay
        lda copper,y
        sta LCOL,x
        dex
        bpl -
        rts
