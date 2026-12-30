; ============================================================================
;  The title: who did what. Each line slides in from the right, stops to be read, and slides
;  off to the left, for ever. Like the logo it moves on a sine wave: whole characters by
;  redrawing the row, and the 0-7 pixels left over with the VIC's fine scroll ($d016), which
;  the interrupt list turns on just above the row and off just below it.
;
;  Memory is so short by now that this is chopped up to fit eight odd corners that nothing
;  else uses. It is loaded in one piece, and "scatter" (used by boot) deals it out.
; ============================================================================
CROW    = 9                     ; which character row
CRHOLD  = 110                   ; how long each line stays, in fiftieths of a second
NCREDIT = 5
!addr {
crT      = $98                  ; where it is on the wave
crH      = $99                  ; time left to stand still
crN      = $9a                  ; which line
crfine   = $9b                  ; $d016 for its row
}
!macro corner .to, .size {      ; starts a piece: where it goes, and the room there is
        !byte <.to,>.to,.size
}
CREDITS
        +corner $0296,66
!pseudopc $0296 {
credits ldx crT                 ; 0-63 sliding in, 64 stopped, 65-127 sliding out
        cpx #64
        bne +
        dec crH
        beq +                   ; standing still: nothing to do
        rts
+       inx
        bpl +
        ldx crN                 ; gone: the next line
        inx
        cpx #NCREDIT
        bne ++
        ldx #0
++      stx crN
        ldx #0
+       stx crT
        lda #CRHOLD
        sta crH
        lda sinBh,x             ; distance from the middle = 352 - 352 sin
        sta t1
        lda sinBl,x
        ldy #3
-       lsr t1
        ror
        dey
        bne -
        eor #$ff
        sec
        adc #<352
        jmp cred2
        !fill 66-(*-$0296),0
}
        +corner $0300,64
!pseudopc $0300 {
cred2   sta t0
        lda #>352
        sbc t1
        sta t1
        cpx #64                 ; on the right coming in, on the left going out
        bcc +
        tya                     ; (0)
        sec
        sbc t0
        sta t0
        tya
        sbc t1
        sta t1
+       lda t0
        and #7
        ora #$10
        sta crfine
        ldy #3
        lda t1                  ; divide by 8, keeping the sign
-       cmp #$80
        ror
        ror t0
        dey
        bne -
        ldx crN
        lda crtexth,x
        sta crsrc+2
        lda crtextl,x
        sta crsrc+1
        jmp cred3
        !fill 64-(*-$0300),0
}
        +corner $c762,58
!pseudopc $c762 {
cred3   lda crlen,x
        sta crcmp+1
        lda crcol,x
        sta crc+1
        lda t0                  ; first letter to show = -(column it starts at)
        clc
        adc crmid,x
        eor #$ff
        tay
        iny
        ldx #0
-       lda #BLANK
crcmp   cpy #0                  ; (off either end: blank)
        bcs +
crsrc   lda $0200,y
+       sta SCREEN+CROW*40,x
crc     lda #1
        sta COLRAM+CROW*40,x
        iny
        inx
        cpx #40
        bne -
        rts
        !fill 58-(*-$c762),0
}
        +corner $024a,54
!pseudopc $024a {
cron    lda crfine              ; interrupt, just above the row
        sta $d016
        jmp muxnext
; for each line: where its words are, how many letters, its first column when centred, colour
crtextl !byte <crw0,<crw1,<crw2,<crw3,<crw4
crtexth !byte >crw0,>crw1,>crw2,>crw3,>crw4
crlen   !byte crw1e-crw0,crw2e-crw1,crw3e-crw2,crw4e-crw3,crw5e-crw4
crmid   !byte (41-(crw1e-crw0))/2,(41-(crw2e-crw1))/2,(41-(crw3e-crw2))/2,(41-(crw4e-crw3))/2,(41-(crw5e-crw4))/2
crcol   !byte 7,3,5,7,1
lgcheck rol                     ; (part of title2.asm) A, carry = where a row of the logo starts.
        cmp lgold,x             ; Is that what is on the screen already? Then there is no need
        beq +                   ; to draw it: the fine scroll does the rest
        sta lgold,x
        lsr                     ; (carry back)
        jmp lgdraw
+       jmp lgsame
        !fill 54-(*-$024a),0
}
!ct scr
        +corner $0399,47
!pseudopc $0399 {
crw0    !text "code by claude"
crw1e
crw3    !text "his meaty human accomplice"
crw4e
        !fill 47-(*-$0399),0
}
        +corner $03d6,42
!pseudopc $03d6 {
crw1    !text "graphics by claude"
crw2e
crw4    !text "was merely the director"
crw5e
        !fill 42-(*-$03d6),0
}
        +corner $05d5,43
!pseudopc $05d5 {
crw2    !text "sound and voices by claude"
crw3e
        !fill 43-(*-$05d5),0
}
        +corner $0736,34
!pseudopc $0736 {
m0      !byte 7,6,1             ; (moved here to make room)
        !text "one man  one gun  a sky full"
        !byte $ff
        !fill 34-(*-$0736),0
}
!ct raw
        !byte 0,0,0

scatter lda #<CREDITS           ; deal out the pieces
        sta src
        lda #>CREDITS
        sta src+1
--      ldy #0
        lda (src),y
        sta dst
        iny
        lda (src),y
        beq scdone
        sta dst+1
        iny
        lda (src),y
        tax
        sec                     ; (the words start 3 further on: aim 3 lower to match)
        lda dst
        sbc #3
        sta dst
        bcs +
        dec dst+1
+       iny
-       lda (src),y
        sta (dst),y
        iny
        dex
        bne -
        tya
        clc
        adc src
        sta src
        bcc --
        inc src+1
        bne --
scdone  rts
