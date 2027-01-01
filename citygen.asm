; ============================================================================
;  Building a city. The city scrolls by table: one byte for each of its 39 x 7 cells at
;  each of 65 camera positions says which character to show. There is no room for eight
;  such tables, so between waves the lights go out and this works out the next one from a
;  short list of buildings (cities.py), a little at a time, while the game waits for the beam.
;  cities.py has the same method in Python.
; ============================================================================
FARMID     = $0100                 ; (the quiet end of the stack page) what the middle and far
                                ; layers show in the 4 pixels from here: pattern no. and bits
COMB    = $cf00                 ; the character for each pair of those, once made
KEYM    = $c79c                 ; what the characters made so far look like
KEYF    = $ff90
SOLID   = CITYCH+5
NEARN   = 7
MAXCH   = 256-CITYCH-NEARN
PX      = 190
; do one small piece of the work and return. cbuild is the stage: 1 start, 2 the rows, 3 the cells
citystep
        lda cbuild
        cmp #2
        beq +
        bcc ++
        jmp citycells
+       jmp cityrow
++
; ---- 1: a new city
        ldx cityno
        lda citylo,x
        sta cptr
        lda cityhi,x
        sta cptr+1
        lda #<(CHARSET+CITYCH*8)
        sta cdst
        lda #>(CHARSET+CITYCH*8)
        sta cdst+1
        ldx #0                  ; the seven kinds of window in the near buildings
--      ldy #3
        lda (cptr),y
        sta ct
        ldy #0
-       sty cy
        ldy ct
        lda styles,y
        inc ct
        ldy cy
        cmp #1
        bcc +
        beq ++
        lda neard,x
        bcs +++
+       lda #$ff
        bcc +++
++      lda nearu,x
+++     sta (cdst),y
        iny
        cpy #8
        bne -
        lda cdst
        clc
        adc #8
        sta cdst
        bcc +
        inc cdst+1
+       inx
        cpx #NEARN
        bne --
        lda #0
        sta cgn
        sta cgr
        sta cdst
        lda #>CITYA
        sta cdst+1
        inc cbuild
        rts
; ---- 2: one row of it: what is in each layer
cityrow jsr blackout            ; (again, in case a bomb has left a mark)
        lda #0
        tax
-       sta COMB,x
        inx
        bne -
        ldx #PX+3
-       sta+2 FARMID-1,x
        dex
        bne -
        ldx #55
-       sta nrow,x
        dex
        bpl -
        sta cgm
        sta cbm
        sta cx
        lda #6
        sta cy
-       jsr building            ; the far skyline
        beq +
        bcc -
        lda #4
        jsr fillpx
        jmp -
+       sta cx
        inc cbm
-       jsr building            ; the middle buildings
        beq cr3
        bcc cmast
        lda #1
        jsr fillpx
        lda cgr                 ; windows on every other floor
        eor ctop
        lsr
        bcs -
        lda cx                  ; (fillpx leaves X at the right-hand end)
        sec
        sbc cw
        asl
        asl
        tax
        inx                     ; second pixel of every other cell
        lsr cw
--      lda FARMID,x
        eor #3
        sta FARMID,x
        txa
        clc
        adc #8
        tax
        dec cw
        bne --
        beq -
cmast   lda cflag               ; a mast just above this roof? (Not in the top row)
        bpl -
        lda cgr
        beq -
        ldx ctop
        dex
        cpx cgr
        bne -
        lda cx
        sec
        sbc cw
        asl
        asl
        adc #5
        tax
        lda FARMID,x
        ora #3
        sta FARMID,x
        bne -
cr3     sta cx
        sta cbm
-       jsr building            ; the near ones, with a random pattern of windows
        beq cr4
        bcc -
        ldx cx
--      dex
        cpx #56
        bcs +
        jsr random
        and #7
        tay
        lda nearid,y
        clc
        adc #CITYCH
        sta nrow,x
+       dec cw
        bne --
        beq -
cr4     sta cm                  ; now turn single pixels into runs of four
        sta cf
        ldx #PX
-       lsr cm
        lsr cm
        lsr cf
        lda FARMID,x
        and #3
        tay
        lda cm
        ora top2,y
        sta cm
        lda FARMID,x
        and #4
        asl
        ora cf
        sta cf
        lda cm                  ; seen this pattern before?
        ldy cgm
--      dey
        bmi +
        cmp midl,y
        bne --
        beq ++
+       ldy cgm
        sta midl,y
        inc cgm
++      tya
        asl
        asl
        asl
        asl
        ora cf
        sta FARMID,x
        dex
        cpx #$ff
        bne -
        lda cgr
        bne +
        jmp cityrow0
+       lda #0
        sta cgc
        sta cgb
        inc cbuild
        rts
top2    !byte 0,$40,$80,$c0

building                        ; next building: Z = no more. Carry = reaches this row
        ldy cy                  ; cx = its right-hand end, cw = width, ctop, cflag
        inc cy
        lda (cptr),y
        cmp #$ff
        bne +
        lda #0
        rts
+       sta cflag
        lsr
        lsr
        lsr
        tay
        and #3
        clc
        adc #2
        sta cw
        tya
        lsr
        lsr
        ldy cbm                 ; (bit 7 means a mast in the middle layer)
        beq +
        and #3
+       clc
        adc cx
        adc cw
        sta cx
        lda cflag
        and #7
        sta ctop
        lda cgr
        cmp ctop
        lda #1                  ; (not zero)
        rts
fillpx  sta ct                  ; add A to every pixel of the building
        lda cw
        asl
        asl
        tay
        lda cx
        asl
        asl
        tax
-       dex
        cpx #PX+3
        bcs +
        lda FARMID,x
        ora ct
        sta FARMID,x
+       dey
        bne -
        rts

; ---- 3: the cells, four camera positions at a time (the near layer steps on every fourth)
citycells
        jsr cityblk
        lda cbuild
        cmp #3
        bne +
; one character of the picture: near building, or whatever shows behind it
cityblk lda cgc
        clc
        adc cgb
        tax
        ldy #0
        lda nrow,x
        beq cbehind
        sta (cdst),y            ; a near building hides everything
        iny
        ldx cgb
        bne +++
        jmp cbnext
+++     sta (cdst),y
        iny
        sta (cdst),y
        iny
        sta (cdst),y
        iny
        jmp cbnext
+       rts
cbehind lda cgc                 ; middle layer: 4 * column + 2 * block. Far: + 1 * block
        asl
        asl
        clc
        adc cgb
        sta cpf
        adc cgb
        sta cpm
        ldx cgb
        bne +
        jmp cblast
+
        lda #3                  ; four characters: 3, 2, 1, 0
        bne +
cblast  lda #0                  ; (or the last alone)
+       sta cbk+1
cbk     lda #0
        clc
        adc #1
        lsr
        clc
        adc cpm
        tax
        lda FARMID,x
        and #$f0
        sta ct
        lda cbk+1
        clc
        adc cpf
        tax
        lda FARMID,x
        and #$0f
        ora ct
        tax
        lda COMB,x
        bne +
        jsr citychar
+       sta (cdst),y
        iny
        dec cbk+1
        bpl cbk
cbnext  tya
        clc
        adc cdst
        sta cdst
        bcc +
        inc cdst+1
+       inc cgb
        lda cgb
        cmp #17
        bne +
        lda #0
        sta cgb
        inc cgc
        lda cgc
        cmp #39
        bne +
        dec cbuild              ; row done
        inc cgr
        lda cgr
        cmp #4
        bne ++
        lda #0                  ; the lower rows' table is elsewhere
        sta cdst
        lda #>CITYB
        sta cdst+1
++      cmp #7
        bne +
        jmp citydone
+       rts

citychar                        ; X = pattern no. and far bits. Which character? Keeps Y
        stx ckey
        sty csy
        txa
        and #15
        sta cf
        txa
        lsr
        lsr
        lsr
        lsr
        tay
        lda midl,y
        sta cm
        sta ct
        ldy #1                  ; the far layer does not matter behind a wall
-       lda ct
        and #3
        beq +
        cmp #3
        beq +
        tya
        eor #$ff
        and cf
        sta cf
+       lsr ct
        lsr ct
        tya
        asl
        tay
        cpy #16
        bne -
        ldx cgn                 ; made one like that before?
-       dex
        bmi +
        lda KEYM,x
        cmp cm
        bne -
        lda KEYF,x
        cmp cf
        bne -
        txa
        clc
        adc #CITYCH+NEARN
        jmp ccgot
+       ldx cgn
        lda #SOLID
        cpx #MAXCH
        bcc +
        jmp ccgot
+        inc cgn
        lda cm
        sta KEYM,x
        lda cf
        sta KEYF,x
        txa
        clc
        adc #CITYCH+NEARN
        pha
        ldx #0                  ; character * 8
        stx cbmp+1
        asl
        rol cbmp+1
        asl
        rol cbmp+1
        asl
        rol cbmp+1
        sta cbmp
        lda cbmp+1
        clc
        adc #>CHARSET
        sta cbmp+1
        ldy #4                  ; which lines have windows and haze
        lda (cptr),y
        sta cwin
        iny
        lda (cptr),y
        sta chaze
        ldy #0
ccline  lda cm
        sta ct
        lda cf
        asl
        asl
        asl
        asl
        sta cx
        ldx #4
-       lda #0
        asl cx                  ; far building at this pixel?
        rol
        sta cfar
        lda #0                  ; and in front of that?
        asl ct
        rol
        asl ct
        rol
        beq ccfar
        cmp #2
        bcc ccwall
        beq ccwin
        cpy #2                  ; mast
        bcs ccwall
ccfar   lda cfar
        beq ccput
        lda chaze               ; haze: some lines are left out
        bmi ccwall
        lda #0
        beq ccput
ccwin   lda cwin
        bpl ccwall
        lda #2                  ; (colours 1 and 2 with their bits the other way round)
        bne ccput
ccwall  lda #1
ccput   lsr
        rol cv
        lsr
        rol cv
        dex
        bne -
        lda cv
        sta (cbmp),y
        asl cwin
        asl chaze
        iny
        cpy #8
        bne ccline
        pla
ccgot   ldx ckey
        sta COMB,x
        ldy csy
        rts

citydone                        ; the lights come on
        lda #0
        sta cbuild
        tay
        lda (cptr),y
        sta citysky
        sta skycol+1
        ora #8
        sta ct
        sta rowcol+8
        sta rowcol+9
        sta rowcol+10
        ldx #119
-       lda ct
        lda COLRAM+320,x        ; (but not the words on the title)
        and #8
        beq +
        lda ct
        sta COLRAM+320,x
+       dex
        bpl -
        iny
        lda (cptr),y
        sta irqkind+2
        iny
        lda (cptr),y
        sta citycol+1
        lda #$ff
        sta stshown
        sta stB
        rts

blackout                        ; all of the city in darkness
        lda #SOLID
        ldx #140
-       sta SCREEN+17*40-1,x
        sta SCREEN+17*40+139,x
        dex
        bne -
        rts
