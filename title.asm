; ============================================================================
;  THE TITLE SCREEN, a program of its own. See titlescr in swarmfall.asm for how it gets here.
;
;  It has the machine to itself, and uses the 16K of memory at $8000 for its picture, where the
;  city's scrolling tables were: a screen, a set of characters and its own sprites.
;
;  What happens on the way down the screen (each is an interrupt, listed at tline):
;    line  13-56   the top border, which is open: eight ships in formation
;          59-106  the logo and the copper bars. Every cycle is accounted for, see KERNEL
;         107-181  the words, and four ships that wander over them. The sliding credits
;         184-236  the city and the man, as in the game
;         243      the panel
;         249      the trick that opens the borders
;         251-287  the bottom border: the scrolling message, in eight more sprites
; ============================================================================
!cpu 6510
!source "build/labels.txt"
!to "build/title.bin",plain
TSC     = $a000                 ; the screen
TCH     = $a800                 ; its characters
TSPR    = $b000                 ; its sprites: 0-7 the message, 8-19 ships, 20-25 the man
LOGOU   = $b700                 ; the logo's characters, and the same half a character to the left
LOGOS   = $b800
FILL    = $b900                 ; a program the program writes: see mkfill
sine    = $bc00
SP      = (TSPR-$8000)/64
TPTR    = TSC+$3f8
BARTOP  = 59                    ; first line of the bars, and how many
NBAR    = 48
!addr {
tfr     = $98                   ; frames
told    = $99
tix     = $9a                   ; which interrupt is next
logoT   = $9b
logoW   = $9c
logoC   = $9d
crT     = $9e                   ; the sliding credits: place on the wave, time to wait, which
crH     = $9f
crN     = $a0
crfine  = $a1
off     = $a2                   ; the message: how far the row of sprites has moved, 0-47
first   = $a3                   ; the sprite on the left
txt     = $a4
tqq      = $a6
tp      = $a7
txx      = $a8
tmp     = $aa
tmp2    = $ab
kp      = $ac
armed   = $ae
tpic    = $af
}
*=BOSSRUN
        sei
        lda #$7f                ; (nobody is talking)
        sta $dd0d
        ldx #0                  ; copy the screen and the characters
-       !for .n,0,7 {
        lda CHARSET+.n*256,x
        sta TCH+.n*256,x
        }
        !for .n,0,3 {
        lda SCREEN+.n*256,x
        sta TSC+.n*256,x
        }
        inx
        bne -
        ldx #159                ; the city goes up a row, as we have room for a panel of our own
-       lda SCREEN+17*40,x
        sta TSC+16*40,x
        lda SCREEN+21*40,x
        sta TSC+20*40,x
        dex
        cpx #$ff
        bne -
        ldx #39
-       lda #ROADCOL
        sta COLRAM+23*40,x
        lda ptext,x
        sta TSC+24*40,x
        cmp #48
        lda #3                  ; words
        bcc +
        lda #1                  ; figures
+       sta COLRAM+24*40,x
        lda #8
        sta COLRAM+16*40,x
        dex
        bpl -
        ldx #0
        ldy #0
-       lda score,x
        jsr hexhi
        sta TSC+24*40+10,y
        lda score,x
        jsr hexlo
        sta TSC+24*40+11,y
        lda hiscore,x
        jsr hexhi
        sta TSC+24*40+24,y
        lda hiscore,x
        jsr hexlo
        sta TSC+24*40+25,y
        iny
        iny
        inx
        cpx #3
        bne -
        lda #$31                ; the game has sprites where !"#$%&'()*+,-./ should be
        sta $01
        ldx #0                  ; (and not all of the letters)
-       lda $d000,x
        sta TCH,x
        lda $d100,x
        sta TCH+$100,x
        inx
        bne -
        ldx #7                  ; but the badge and the bomb are its own
-       lda CHARSET,x
        sta TCH,x
        lda CHARSET+27*8,x
        sta TCH+27*8,x
        dex
        bpl -
        lda #$35
        sta $01
; ---- sprites
        ldx #11                 ; ships
-       txa
        clc
        adc #SPR_ALIEN
        ldy #8
        jsr copyspr
        dex
        bpl -
        jsr build_street        ; the man: gun, body, legs
        ldx #3
-       lda bsp+2,x
        ldy #20
        jsr copyspr
        dex
        bpl -
        ldx #1
-       lda bleg,x
        ldy #24
        jsr copyspr
        dex
        bpl -
        lda #0
        tax
-       sta TSPR,x
        sta TSPR+256,x
        inx
        bne -
; ---- the logo's blocks: characters 64-79, bits 0-3 = top left, top right, bottom...
        ldx #127
-       txa
        lsr
        lsr
        lsr
        sta tmp
        txa
        and #4
        beq +
        lsr tmp
        lsr tmp
+       lda #0
        lsr tmp
        bcc +
        ora #$50
+       lsr tmp
        bcc +
        ora #$05
+       sta TCH+64*8,x
        dex
        bpl -
        ldx #159                ; unpack it: two characters to a byte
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
        ldx #239                ; a clear space for the bars: rows 1-6
-       lda #BLANK
        sta TSC+40,x
        lda #9
        sta COLRAM+40,x
        dex
        cpx #$ff
        bne -
; ---- the words
        ldy #0
twords  lda words,y             ; address, colour, letters, 0
        beq twdone
        sta tw1+2
        sta tw2+2
        iny
        lda words,y
        sta tw1+1
        sta tw2+1
        lda tw1+2
        clc
        adc #(>COLRAM)-(>TSC)
        sta tw2+2
        iny
        lda words,y
        sta tmp
        iny
        ldx #0
-       lda words,y
        iny
        cmp #0
        beq twords
tw1     sta TSC,x
        lda tmp
tw2     sta COLRAM,x
        inx
        bne -
twdone  lda #0
        ldx #armed-tfr
-       sta tfr,x
        dex
        bpl -
        lda #127
        sta crT
        lda #<message
        sta txt
        lda #>message
        sta txt+1
        ldx #3
        lda #$80
-       sta lgold,x
        dex
        bpl -
        ldy #0                  ; a whole sine wave, 11 high
-       tya
        and #127
        tax
        lda sinBh,x
        cpy #128
        bcc +
        eor #$ff
        adc #0                  ; (carry is set)
+       sta sine,y
        iny
        bne -
        jsr showcheat
        jsr mkfill
        jsr tlogic
        jsr tpaint
        lda #0
        sta $d015
        lda $dd00               ; the VIC looks at $8000-$bfff
        and #$fc
        ora #1
        sta $dd00
        lda #((TSC-$8000)/64)|((TCH-$8000)/1024)
        sta $d018
        lda #<tirq
        sta $fffe
        lda #>tirq
        sta $ffff
        lda #0
        sta tix
        lda tline
        sta $d012
        lda #$1b
        sta $d011
        lda #1
        sta $d019
        sta $d01a
        cli
; ---------------------------------------------------------------- once a frame
tloop   lda tfr                 ; the last interrupt of the picture counts
-       cmp told
        beq tloop
        sta told
        jsr tlogic
-       lda $d011               ; the logo and bars, once the beam is past them
        bmi -
        lda $d012
        cmp #BARTOP+NBAR+1
        bcc -
        jsr tpaint
        lda in_fire             ; let go of fire, and press it again
        ora in_roll
        bne +
        lda #1
        sta armed
        bne tloop
+       lda armed
        beq tloop
        sei                     ; ---- off we go. Leave the VIC as the game expects it
        lda #0
        sta $d015
        sta $d01d
        sta $d021
        lda #$1b
        sta $d011
        lda $dd00
        and #$fc
        ora #2
        sta $dd00
        lda #((SCREEN-$4000)/64)|((CHARSET-$4000)/1024)
        sta $d018
        rts

; copy the game's sprite A to our number Y+X. Keeps X
copyspr stx tmp
        sta tmp2
        tya
        clc
        adc tmp
        ldy #0
        sty src
        sty dst
        lsr                     ; * 64
        ror dst
        lsr
        ror dst
        adc #>TSPR
        sta dst+1
        lda tmp2
        lsr
        ror src
        lsr
        ror src
        adc #$40
        sta src+1
        ldy #63
-       lda (src),y
        sta (dst),y
        dey
        bpl -
        rts

; ============================================================================
;  Interrupts
; ============================================================================
tline   !byte 55,120,132,174,184,190,207,237,249,32
tlo     !byte <ibars,<icred,<isky,<icity,<iman,<ihaze,<ilegs,<ipanel,<iopen,<iend
thi     !byte >ibars,>icred,>isky,>icity,>iman,>ihaze,>ilegs,>ipanel,>iopen,>iend
tirq    pha
        txa
        pha
        tya
        pha
        cld
        ldx tix
        lda tlo,x
        sta tjsr+1
        lda thi,x
        sta tjsr+2
tjsr    jsr ibars
        ldx tix
        inx
        cpx #10
        bne +
        ldx #0
+       stx tix
        lda tline,x
        sta $d012
        lda #1
        sta $d019
        pla
        tay
        pla
        tax
        pla
        rti

icred   lda crfine
        sta $d016
        rts
isky    lda #$10
        sta $d016
        lda skycol+1
        sta $d021
        rts
icity   ldx #6
        jsr waitx
        lda citycol+1
        sta $d023
        rts
iman    ldx #3                  ; gun outline, gun, body outline, body
        ldy #6
-       lda bsx+2,x
        sta $d004,y
        lda bsy+2,x             ; (the city is a row higher here)
        sec
        sbc #8
        sta $d005,y
        lda bsc+2,x
        sta $d029,x
        txa
        clc
        adc #SP+20
        sta TPTR+2,x
        dey
        dey
        dex
        bpl -
        lda bsmsb
        sta $d010
        lda #%00101000
        sta $d01c
        lda #14
        sta $d025
        lda #10
        sta $d026
        lda #%00111100
        sta $d015
        rts
ihaze   ldx #7
        jsr waitx
        lda irqkind+2
        sta $d021
        lda #LEG_Y-8
        sta $d009
        sta $d00b
        rts
ilegs   ldx #8
        jsr waitx
        lda #SP+24
        sta TPTR+4
        lda #SP+25
        sta TPTR+5
        lda bleg+2
        sta $d02c
        rts
ipanel  ldx #7                  ; the message: half of it, then the panel, then the rest
        ldy #14
-       lda rainbow,x
        sta $d027,x
        lda mxl,x
        sta $d000,y
        lda my,x
        sta $d001,y
        txa
        clc
        adc #SP
        sta TPTR,x
        cpx #4
        bne +
        ldx #9
        jsr waitx
        lda #$18
        sta $d016
        lda #0
        sta $d021
        sta $d01c
        lda #11
        sta $d023
        ldx #4
+       dey
        dey
        dex
        bpl -
        lda mmsb
        sta $d010
        lda #$ff
        sta $d01d
        sta $d015
        rts
iopen   lda #$93                ; 24 rows high, just as the VIC has gone by the place where 24
        sta $d011               ; rows end, and before that where 25 do: it never starts the
        rts                     ; border. (And the next interrupt is at line 256+32)
iend    lda #$1b
        sta $d011
        ldx #7                  ; the ships at the top
        ldy #14
-       lda sxl,x
        sta $d000,y
        lda sy_,x
        sta $d001,y
        lda spic,x
        sta TPTR,x
        lda scol,x
        sta $d027,x
        dey
        dey
        dex
        bpl -
        lda smsb
        sta $d010
        lda #$ff
        sta $d01c
        lda #0
        sta $d01d
        lda #12
        sta $d025
        lda #1
        sta $d026
        lda #$10
        sta $d016
        jsr read_input
        jsr cheatkey
        jsr sound
        inc tfr
        rts

; ---- somebody typing CHEATER? Is the next letter of it down?
cheatkey
        ldx cheatp
        lda ckrow,x
        sta $dc00
        lda $dc01
        and ckbit,x
        bne +
        inc cheatp
        cpx #6
        bne +
        lda cheat               ; all of it: on, or off again
        eor #$ff
        sta cheat
        lda #0
        sta cheatp
        lda #7
        jsr sfx1
        jsr showcheat
+       lda #$7f                ; (the mouse needs this)
        sta $dc00
        rts
showcheat
        ldx #6
-       lda #BLANK
        bit cheat
        bpl +
        lda cktext,x
+       sta TSC+15*40+16,x
        lda #7
        sta COLRAM+15*40+16,x
        dex
        bpl -
        rts
ckrow   !byte $fb,$f7,$fd,$fd,$fb,$fd,$fb
ckbit   !byte $10,$20,$40,$04,$40,$40,$02
cktext  !scr "cheater"

; ---- KERNEL. For each line of the logo and bars, four things change: the sideways scroll, the
;      background, the border and the colour of the letters. The first has to wait until the VIC
;      has finished with the line above, and the last must be done before it starts on this
;      one. On every eighth line the VIC stops the processor to fetch characters, and that
;      leaves 22 cycles. They are just enough:
!macro bar {
        lda #0                  ; bars                  cycle 55, where the VIC lets go
        ldx #$10                ; scroll
        stx $d016               ;                             62
        sta $d020               ;                              3 of the next line: out of sight
        sta $d021               ;                              7
        ldy #7                  ; letters
        sty $d022               ;                             13, and the VIC starts at 16
}
BLK     = 18                    ; its length, and where the three numbers are in it
BB      = 1
BS      = 3
BL      = 14
PAD     = 21
ibars   ldx #5                  ; start at an exact cycle
        jsr waitx
        !ifndef KWAIT { KWAIT = 11 }
        !ifndef KNOP { KNOP = 2 }
        ldx #KWAIT
-       dex
        bne -
        !fill KNOP,$ea
kernel  !for .i,0,NBAR {
        !if .i > 0 & ((.i-1)&7) != 0 { ; after the lines the VIC does not interrupt: 41 cycles
        !if (.i & 7) != 0 {
        !fill 19,$ea
        bit $02
        } else {                ; (39 before one that it will: the VIC wants the bus from
        !fill 16,$ea            ; cycle 12, and all but the very last step must be over)
        bit $02
        bit $0200
        }
        }
        +bar
        }
        lda #$0f                ; ---- four ships to wander over the words
        sta $d015
        ldx #3
        ldy #6
-       lda sxl+8,x
        sta $d000,y
        lda sy_+8,x
        sta $d001,y
        lda spic+8,x
        sta TPTR,x
        lda scol+8,x
        sta $d027,x
        dey
        dey
        dex
        bpl -
        lda smsb+1
        sta $d010
        rts

; ============================================================================
;  Everything that moves, but for the logo
; ============================================================================
; add a sine wave to txx: A = place on it, Y = size: 0 = 11, 1 = 22, 2 = 44, 3 = 88. Keeps X
addwave stx tmp2
        sta tp
        and #127
        tax
        lda sinBl,x
        sta tqq
        lda sinBh,x
        cpy #0
        beq +
-       asl tqq
        rol
        dey
        bne -
+       ldx tmp2
        bit tp
        bmi +
        clc
        adc txx
        sta txx
        bcc ++
        inc txx+1
++      rts
+       eor #$ff
        sec
        adc txx
        sta txx
        bcs ++
        dec txx+1
++      rts

tlogic  lda tfr                 ; ---- ships. Their legs, or wings
        lsr
        lsr
        lsr
        and #3
        cmp #3
        bne +
        lda #1
+       sta tpic
        ldy #0                  ; the eight at the top sway together
        sty txx
        sty txx+1
        lda tfr
        iny
        jsr addwave
        ldx #7
-       lda txx
        clc
        adc formx,x
        sta sxl,x
        lda txx+1
        adc formxh,x
        lsr                     ; ninth bits: ship 0 ends up in bit 0
        rol smsb
        txa                     ; but each goes up and down a little behind the one before
        asl
        asl
        asl
        adc tfr
        asl
        tay
        lda sine,y
        clc
        adc #24
        sta sy_,x
        lda sbase,x
        clc
        adc tpic
        sta spic,x
        dex
        bpl -
        ldx #3                  ; the four below: two waves across, one up and down
tship   lda #172
        sta txx
        lda #0
        sta txx+1
        txa
        lsr
        ror
        ror
        clc
        adc tfr
        pha
        ldy #3
        jsr addwave
        pla
        asl
        adc shph,x
        ldy #2
        jsr addwave
        lda txx
        sta sxl+8,x
        lda txx+1
        lsr
        rol smsb+1
        lda #136
        sta txx
        lda tfr
        asl
        adc shph,x
        ldy #1
        jsr addwave
        lda txx
        sta sy_+8,x
        lda sbase+8,x
        clc
        adc tpic
        sta spic+8,x
        dex
        bpl tship
; ---- the message. Eight sprites, twice as wide as normal, 48 pixels each: three letters. They
;      all move left, and when the first has gone it is given the next three letters and becomes
;      the last. So no pixels need to be shifted
        lda off
        clc
        adc #2
        cmp #48
        bne +
        jsr refill
        lda #0
+       sta off
        ldx #0
        stx mmsb
        lda #24                 ; X of the first
        sec
        sbc off
        sta txx
        lda #0
        sbc #0
        sta txx+1
        ldy first
-       lda txx
        sta mxl,y
        lda txx+1
        beq mok
        bpl mneg
        lda txx                  ; to the left of 0 comes 503
        sec
        sbc #8
        sta mxl,y
mneg      lda mmsb
        ora bits,y
        sta mmsb
mok     lda txx
        clc
        adc #48
        sta txx
        bcc +
        inc txx+1
+       iny
        tya
        and #7
        tay
        inx
        cpx #8
        bne -
        ldx #7                  ; up and down
-       txa
        sec
        sbc first
        and #7
        asl
        asl
        asl
        asl
        asl
        sta tp
        lda off                 ; (the wave stays still as the letters go through it)
        lsr
        eor #$ff
        sec
        adc tp
        adc tfr
        adc tfr
        tay
        lda sine,y
        cmp #$80                ; half
        ror
        sta my,x
        dex
        bpl -
; ---- the credits that slide in from the right, stop to be read and slide off to the left
        ldx crT
        cpx #64
        bne +
        dec crH
        beq +
        rts
+       inx
        bpl +
        ldx crN
        inx
        cpx #5
        bne ++
        ldx #0
++      stx crN
        ldx #0
+       stx crT
        lda #110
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
        sta t0
        lda #>352
        sbc t1
        sta t1
        cpx #64
        bcc +
        tya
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
        lda t1
-       cmp #$80
        ror
        ror t0
        dey
        bne -
        ldx crN
        lda crtext,x
        sta crsrc+1
        lda crtexth,x
        sta crsrc+2
        lda crlen,x
        sta crcmp+1
        lda crcol,x
        sta crc+1
        lda t0
        clc
        adc crmid,x
        eor #$ff
        tay
        iny
        ldx #0
-       lda #BLANK
crcmp   cpy #0
        bcs +
crsrc   lda message,y
+       sta TSC+9*40,x
crc     lda #1
        sta COLRAM+9*40,x
        iny
        inx
        cpx #40
        bne -
        rts

refill  lda first               ; the next three letters into sprite "first"
        tax
        inx
        txa
        and #7
        sta first
        dex
        lda #0
        sta dst
        txa
        lsr
        ror dst
        lsr
        ror dst
        adc #>TSPR
        sta dst+1
        ldx #0
rfch    ldy #0
        lda (txt),y
        bne +
        lda #<message           ; the end: round again
        sta txt
        lda #>message
        sta txt+1
        bne rfch
+       inc txt
        bne +
        inc txt+1
+       sty src+1
        asl
        asl
        rol src+1
        asl
        rol src+1
        sta src
        lda src+1
        adc #>TCH
        sta src+1
        stx tmp                 ; each row of the letter goes in twice, three bytes apart
        txa
        clc
        adc #3
        sta tmp2
-       lda (src),y
        sty tp
        ldy tmp2
        sta (dst),y
        iny
        iny
        iny
        sta (dst),y
        iny
        iny
        iny
        sty tmp2
        ldy tp
        iny
        cpy #8
        bne -
        ldx tmp
        inx
        cpx #3
        bne rfch
        rts

; ============================================================================
;  The logo slides in on a sine wave and goes on rippling, and the bars go up and down
; ============================================================================
tpaint  ldy logoT               ; how far has it slid? The first quarter of a sine wave
        cpy #64
        beq +
        inc logoT
+       inc logoW
        inc logoW
        inc logoC
        lda sinBh,y
        sta t1
        lda sinBl,y
        ldx #3
-       lsr t1
        ror
        dex
        bne -
        sec
        sbc #<357
        sta t0
        lda t1
        sbc #>357
        sta t1
lgrow   lda #99                 ; a character row: the ripple on each of its lines
        sta t2
        txa                     ; (one wave is four times the height of the logo)
        asl
        clc
        adc logoW
        tay
-       lda sine,y
        cmp #$80
        ror
        clc
        adc #5
        sta tfine,x
        cmp t2
        bcs +
        sta t2                  ; the least of them
+       iny
        iny
        inx
        txa
        and #7
        bne -
        lda t0                  ; the characters take care of that, in steps of 4 pixels
        clc
        adc t2
        sta t3
        lda t1
        adc #0
        sta t4
        lda t3
        and #3
        sec
        sbc t2
        sta t2                  ; and the hardware of the rest
-       dex
        lda tfine,x
        clc
        adc t2
        cmp #8
        bcc +
        lda #7
+       ora #$10
        sta tfine,x
        txa
        and #7
        bne -
        stx t5
        lsr t4
        ror t3
        lsr t4
        ror t3                  ; (small enough for the sign to look after itself)
        txa
        lsr
        lsr
        lsr
        tay                     ; which row
        lda #0
        sec
        sbc t3
        cmp #$80
        ror
        sta t2                  ; first column of it to show, and carry: half a character on
        rol
        cmp lgold,y             ; there already? Then the fine scroll does the rest
        beq lgsame
        sta lgold,y
        lsr
        lda #>LOGOU
        bcc +
        lda #>LOGOS
+       sta lgsrc+2
        txa                     ; line 0, 8, 16, 24 -> row * 40
        asl
        asl
        adc t5
        sta lgsrc+1
        clc
        adc #<(TSC+2*40)
        sta lgdst+1
        ldy t2
        ldx #0
lgcell  lda #64
        cpy #40
        bcs lgdst
lgsrc   lda LOGOU,y
lgdst   sta TSC+2*40,x
        iny
        inx
        cpx #40
        bne lgcell
lgsame  lda t5
        clc
        adc #8
        tax
        cpx #32
        beq +
        jmp lgrow
+
; ---- the bars
        ldx #NBAR+15
        lda #0
-       sta bars,x
        dex
        bpl -
        ldx #2
-       lda tfr
        clc
        adc barph,x
        and #127
        tay
        lda sinBl,y             ; 0-22
        asl
        lda sinBh,y
        rol
        sta tmp
        lda tfr
        clc
        adc barph,x
        bmi +
        lda #28
        clc
        adc tmp
        bne ++
+       lda #28
        sec
        sbc tmp
++      tay                     ; its first line
        lda barst,x
        sta tmp
        stx tmp2
        tax
--      lda barcol,x
        beq +
        sta bars-4,y
        iny
        inx
        bne --
+       ldx tmp2
        dex
        bpl -
        lda logoC               ; ---- put it all into the kernel
        and #15
        tay
        jmp FILL

; ---- write the program that does that, at FILL, a pair of instructions for each number:
;      lda <where it is> : sta <where it goes>. A loop would take five times as long
mkfill  lda #<FILL
        sta dst
        lda #>FILL
        sta dst+1
        lda #<kernel
        sta kp
        lda #>kernel
        sta kp+1
        ldx #0
mkline  lda #<(bars+8)          ; the bar behind this line
        ldy #>(bars+8)
        sta src
        sty src+1
        lda #$ad
        ldy #BB
        jsr pair
        txa
        sec
        sbc #8                  ; the logo is lines 8 to 39 of it
        cmp #32
        bcs +
        lda #<(tfine-8)
        ldy #>(tfine-8)
        sta src
        sty src+1
        lda #$ad
        ldy #BS
        jsr pair
        lda #<(copper-8)
        ldy #>(copper-8)
        sta src
        sty src+1
        lda #$b9                ; (this one is lda ...,y)
        ldy #BL
        jsr pair
+       txa
        and #7
        beq +
        lda #PAD
+       clc
        adc #BLK
        adc kp
        sta kp
        bcc +
        inc kp+1
+       inx
        cpx #NBAR
        bne mkline
        lda #$60                ; rts
        bne put

pair    sty tmp                 ; A = which lda, from src+X, to kp+Y
        jsr put
        txa
        clc
        adc src
        php
        jsr put
        plp
        lda src+1
        adc #0
        jsr put
        lda #$8d
        jsr put
        lda kp
        clc
        adc tmp
        php
        jsr put
        plp
        lda kp+1
        adc #0
put     ldy #0
        sta (dst),y
        inc dst
        bne +
        inc dst+1
+       rts

; ============================================================================
;  Tables
; ============================================================================
formx   !byte <38,<74,<110,<146,<182,<218,<254,<290
formxh  !byte 0,0,0,0,0,0,0,1
shph    !byte 0,80,150,210
sbase   !byte SP+8,SP+12,SP+8,SP+16,SP+16,SP+8,SP+12,SP+8,SP+8,SP+12,SP+16,SP+12
scol    !byte 13,10,13,3,3,13,10,13,13,10,3,10
barph   !byte 0,85,170
barst   !byte bar1-barcol,bar2-barcol,bar3-barcol
barcol
bar1    !byte 6,6,4,14,4,6,6,0
bar2    !byte 9,9,2,8,2,9,9,0
bar3    !byte 11,11,5,13,5,11,11,0
rainbow !byte 7,10,4,14,3,5,13,1
copper  !byte 1,7,7,10,10,10,7,7,1,13,13,3,3,3,13,13    ; (16 long, and it goes round)
        !byte 1,7,7,10,10,10,7,7,1,13,13,3,3,3,13,13
        !byte 1,7,7,10,10,10,7,7,1,13,13,3,3,3,13,13
!ct scr
!macro at .r,.c,.col { !byte >(TSC+.r*40+.c),<(TSC+.r*40+.c),.col }
LOGO    !bin "build/logo.bin"
ptext   !text "    score 000000     hi 000000          "
words   +at 7,6,1
        !text "one man  one gun  a sky full",0
        +at 11,8,3
        !text "a d or joystick 2   run",0
        +at 12,8,3
        !text "mouse in port 1     aim",0
        +at 13,8,3
        !text "buttons  fire   smart bomb",0
        +at 14,8,3
        !text "space or fire 2    dive",0
        +at 16,13,7
        !text "click to start",0
        !byte 0
crtext  !byte <cw0,<cw1,<cw2,<cw3,<cw4
crtexth !byte >cw0,>cw1,>cw2,>cw3,>cw4
crlen   !byte cw1-cw0,cw2-cw1,cw3-cw2,cw4-cw3,cw5-cw4
crmid   !byte (41-(cw1-cw0))/2,(41-(cw2-cw1))/2,(41-(cw3-cw2))/2,(41-(cw4-cw3))/2,(41-(cw5-cw4))/2
crcol   !byte 7,3,5,7,1
cw0     !text "code by claude"
cw1     !text "graphics by claude"
cw2     !text "sound and voices by claude"
cw3     !text "his meaty human accomplice"
cw4     !text "was merely the director"
cw5
message !source "message.asm"
        !byte 0
tend
; not stored, only used
lgold   = tend
sxl     = lgold+4
sy_     = sxl+12
spic    = sy_+12
smsb    = spic+12
mxl     = smsb+2
my      = mxl+8
mmsb    = my+8
tfine   = mmsb+1
bars    = tfine+32
!if bars+NBAR+16 > $fdff { !error "title too long" }
