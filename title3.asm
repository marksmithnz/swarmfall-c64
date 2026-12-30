; ---- the title: the interrupt that shows them (see title1.asm)
!macro line {                   ; 16 cycles, landing in the border
        lda LFINE,x
        ldy LCOL,x
}
logoirq ldx #5                  ; to the right-hand end of a line above the logo
        jsr waitx
        ldx #LGWAIT             ; and a little further
-       dex
        bne -
        !if LGNOP > 0 { !fill LGNOP,$ea }
        ldx #0
        +line
        sta $d016
        sty $d022
        !for .r,0,3 {
        inx                     ; the VIC has just fetched characters: 20 cycles left
        +line
        !if .r = 0 { nop }      ; (after the first, the branch below took these two)
        sta $d016
        sty $d022
        bit t5
-       inx                     ; and seven lines of 63
        +line
        jsr lgpad
        cpx #.r*8+8
        sta $d016
        sty $d022
        bne -
        }
        jmp spon
lgpad   jsr +                   ; 40 cycles
+       nop
        nop
        nop
        nop
        rts
