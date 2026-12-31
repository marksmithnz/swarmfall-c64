; ============================================================================
;  The mothership: every fifth wave from wave 10. This is a separate program: it is stored
;  packed (pack.py) and unpacked over the city's scrolling tables, which are not needed as
;  the street does not scroll during the fight. It uses the main program's routines.
;  The ship is made of PETSCII shapes from the character ROM (boss_art.py).
; ============================================================================
!cpu 6510
!source "build/labels.txt"
!to "build/boss.bin",plain
PODHP   = 10                    ; hits each pod can take
ENTER   = 4                     ; frames for each step down
SAVW    = $a000                 ; what is under it all, put back afterwards
SAVC    = $a680
SAVS    = $a700
SAVR    = $a880
BM      = $a900                 ; the whole ship: characters, colours
BC      = $ab40
SNAP    = $aea8                 ; the city as it stands
BCH     = 129                   ; its characters take the place of the moon and stars
PICS    = SPR_ALIEN             ; and its sprites that of the first aliens
CORESL  = 7
*=BOSSRUN
        jmp binit
        jmp bframe
        jmp bwave
        jmp bend
        jmp shock
shipd   !byte 0
estep   !byte 0
npods   !byte 0
btim    !byte 0
said    !byte 0
left    !byte 0
rowc    !byte 0
colc    !byte 0
qT      !byte 0                 ; the next earthquake, in fours of frames
qS      !byte 0                 ; how long this one has to go
shT     !byte 0                 ; the pods' shield: its clock...
podw    !byte 0                 ; ...and whose it is ($ff nobody's)

; ---- copying, from a list
copies  sta cpend               ; X = first entry, A = the one after the last, Y = 2 to go
        sty cpdir               ; from right to left
        stx cpi
cploop  ldy cpi
        ldx cpdir
        lda cpleft,y
        sta src,x
        lda cplefth,y
        sta src+1,x
        txa
        eor #2
        tax
        lda cpright,y
        sta src,x
        lda cprighth,y
        sta src+1,x
        lda cplen,y
        tax
        ldy #0
-       lda (src),y
        sta (dst),y
        iny
        dex
        bne -
        inc cpi
        lda cpi
        cmp cpend
        bne cploop
        rts
cpi     !byte 0
cpend   !byte 0
cpdir   !byte 0
SPA     = $4000+PICS*64
cpleft  !byte <WORLD,<(WORLD+256),<(WORLD+512),<(WORLD+768),<(CHARSET+BCH*8),<SPA,<(SPA+256),<rowstars,<(SCREEN+680),<(SCREEN+820),<pics,<(pics+256)
cplefth !byte >WORLD,>(WORLD+256),>(WORLD+512),>(WORLD+768),>(CHARSET+BCH*8),>SPA,>(SPA+256),>rowstars,>(SCREEN+680),>(SCREEN+820),>pics,>(pics+256)
cpright !byte <SAVW,<(SAVW+256),<(SAVW+512),<(SAVW+768),<SAVC,<SAVS,<(SAVS+256),<SAVR,<SNAP,<(SNAP+140),<SPA,<(SPA+256)
cprighth !byte >SAVW,>(SAVW+256),>(SAVW+512),>(SAVW+768),>SAVC,>SAVS,>(SAVS+256),>SAVR,>SNAP,>(SNAP+140),>SPA,>(SPA+256)
cplen   !byte 0,0,0,0,104,0,128,16,140,140,0,128

binit   ldx #0                  ; save what we are about to change, and bring in the pictures
        ldy #0
        lda #12
        jsr copies
        lda #0                  ; the shapes, from the character ROM
        sta rowc
        lda #<(CHARSET+BCH*8)
        sta dst
        lda #>(CHARSET+BCH*8)
        sta dst+1
bichar  ldx rowc
        lda #0
        sta src+1
        lda shapes,x
        asl
        rol src+1
        asl
        rol src+1
        asl
        rol src+1
        sta src
        lda src+1
        clc
        adc #$d0
        sta src+1
        ldy #7
        ldx #1
        sei
        stx $dd0d               ; (no speech samples while the ROM is in the way)
        nop
        nop
        nop
        lda #$31
        sta $01
-       lda (src),y
        sta SHBUF,y
        dey
        bpl -
        lda #$35
        sta $01
        lda spst
        cmp #3
        bne +
        jsr spon
+       cli
        ldy #7
-       lda SHBUF,y
        ldx rowc
        cpx #NSHAPE             ; the last few are mirror images
        bcc +
        ldx #8
--      lsr
        rol t0
        dex
        bne --
        lda t0
+       sta (dst),y
        dey
        bpl -
        lda dst
        clc
        adc #8
        sta dst
        inc rowc
        lda rowc
        cmp #NSHAPE+NMIRR
        bne bichar
; ---- unfold the ship
        lda #<shipmap
        sta src
        lda #>shipmap
        sta src+1
        lda #0
        sta dst
        sta rowc
        lda #>BM
        sta dst+1
birow   ldy #0
-       lda (src),y
        pha
        and #15
        tax
        lda lefts,x
        sta (dst),y
        lda rights,x
        sta t0
        tya
        eor #$ff
        clc
        adc #40                 ; 39 - Y
        sty colc
        tay
        sty t1
        lda t0
        sta (dst),y
        lda dst                 ; colours: the same place in the other table
        clc
        adc #<(BC-BM)
        sta bgp
        lda dst+1
        adc #>(BC-BM)
        sta bgp+1
        pla
        lsr
        lsr
        lsr
        lsr
        sta (bgp),y
        ldy colc
        sta (bgp),y
        iny
        cpy #20
        bne -
        lda src
        clc
        adc #20
        sta src
        bcc +
        inc src+1
+       lda dst
        clc
        adc #40
        sta dst
        bcc +
        inc dst+1
+       inc rowc
        lda rowc
        cmp #14
        bne birow
; ---- an empty black sky
        lda #BLANK
        ldx #0
-       sta SCREEN,x
        sta SCREEN+256,x
        sta SCREEN+384,x
        sta WORLD,x
        sta WORLD+256,x
        sta WORLD+512,x
        sta WORLD+768,x
        inx
        bne -
        txa
        ldx #15
-       sta rowstars,x
        dex
        bpl -
        sta skycol+1
        sta bT
        sta said
        sta qS
        sta jetT
        ldx #NX-1
-       sta ast,x
        sta aflash,x
        lda #$ff
        sta key,x
        lda #0
        dex
        bpl -
        lda #<-14
        sta shipd
        lda #110
        sta qT
        sta shT
        lda #1
        sta bossOn
        sta estep
        lda #$ff
        sta podw
        ldy #7                  ; how many pods this time?
        lda wave
        cmp #20
        bcs +
        ldy #5
        cmp #15
        bcs +
        ldy #3
+       sty npods
        ldx #6
-       lda podkind,x
        sta atype,x
        dex
        bpl -
        lda #6
        jmp sfx1

; ---------------------------------------------------------------- once a frame
bframe  inc tick
        lda #1
        sta alive
        lda bossOn
        cmp #5
        bne +
        jmp bdie
+       cmp #1
        bne +
        dec estep               ; coming down, a row at a time
        bne ++
        lda #ENTER
        sta estep
        inc shipd
        jsr drawship
        lda shipd
        bne ++
        jsr landed
++      jmp bpods
+       cmp #3
        bne +
        jsr bopen
        jmp bpods
+       cmp #4
        bne bpods
        jsr bcore
; ---- the pods
bpods   jsr extras
        lda #0
        sta left
        ldx npods
        dex
bploop  lda podx,x
        sta apxl,x
        lda podxh,x
        sta apxh,x
        lda pody,x
        sta apy,x
        ldy bossOn
        cpy #1
        bne ++
        lda shipd               ; on the way in: 8 lines higher for each row to go
        asl
        asl
        asl
        clc
        adc pody,x
        cmp #48
        bcc +
        cmp pody,x
        beq +++
        bcc +++
+       lda #$ff
+++     sta key,x
        jsr podpic
        jmp bpnext
++      sta key,x
        lda ast,x
        bne +
        lda tick                ; destroyed: it smoulders
        lsr
        lsr
        lsr
        and #1
        clc
        adc #8
        sta apcol,x
        lda #PICS+2
        sta apic,x
        jmp bpnext
+       inc left
        cmp #2
        bne bpact
        inc atim,x
        lda atim,x
        cmp #1
        bne +
        jsr points
+       lda atim,x
        cmp #24
        bcc +
        lda #0
        sta ast,x
        beq bpnext
+       lsr
        lsr
        clc
        adc #SPR_BOOM
        sta apic,x
        lda #7
        sta apcol,x
        bne bpnext
bpact   lda aflash,x
        beq +
        dec aflash,x
+       jsr podpic
        lda bossOn
        cmp #2
        bne bpnext
        lda mode
        cmp #1
        bne bpnext
        dec atim,x
        bne bpnext
        jsr random
        and #63
        ldy atype,x
        adc podrate,y
        sta atim,x
        lda atype,x
        beq +
        jsr trybeam
        jmp bpnext
+       lda apy,x               ; (from under the hull)
        clc
        adc #26
        sta apy,x
        jsr dropb
bpnext  dex
        bmi +
        jmp bploop
+       lda bossOn
        cmp #2
        bne +
        lda left
        bne +
        inc bossOn              ; all gone: the doors open
        lda #60
        sta btim
        lda #11
        jmp sfx2
+       rts
podrate !byte 56,96

podpic  cpx podsh+1             ; its picture and colour. Shielded?
        beq +
        cpx podw                ; or about to be? Then it flickers
        bne ++
        lda tick
        and #4
        bne ++
+       lda #PICS+5
        sta apic,x
        lda #3
        ldy aflash,x
        beq +
        lda #1
+       sta apcol,x
        rts
++      lda atype,x
        eor #1
        clc
        adc #PICS
        sta apic,x
        ldy atype,x
        lda podcol,y
        ldy aflash,x
        beq +
        lda #1
+       ldy bT
        beq +
        cpx beamer
        bne +
        cpy #LOCK               ; red until it has taken aim, then yellow
        lda #0
        rol
        asl
        sta t0
        tya
        lsr
        and #1
        ora t0
        tay
        lda glowcol,y
+       sta apcol,x
        rts
podcol  !byte 5,10

points  txa                     ; 900 for a pod
        pha
        lda #3
        sta colc
-       ldx #2
        jsr add_score
        dec colc
        bne -
        pla
        tax
        rts

; ---- draw as much of the ship as is on the screen
drawship
        lda #<BM
        sta src
        sta bgp
        lda #>BM
        sta src+1
        lda #0
        sta rowc
dsrow   lda rowc
        clc
        adc shipd
        bmi dsnext
        tax
        jsr rowptrs
        lda src
        clc
        adc #<(BC-BM)
        sta bgp
        lda src+1
        adc #>(BC-BM)
        sta bgp+1
        ldy #38                 ; (the last column is behind the border)
-       lda (src),y
        sta (scr),y
        lda (bgp),y
        sta (clr),y
        dey
        bpl -
dsnext  lda src
        clc
        adc #40
        sta src
        bcc +
        inc src+1
+       inc rowc
        lda rowc
        cmp #14
        bne dsrow
        rts

landed  lda #2                  ; in place. From now on bombs can fall in front of it
        sta bossOn
        ldx #13
-       lda #1
        sta rowstars,x
        dex
        bpl -
        lda #<BM
        sta src
        lda #>BM
        sta src+1
        lda #<WORLD
        sta dst
        lda #>WORLD
        sta dst+1
        ldx #14
--      ldy #39
-       lda (src),y
        sta (dst),y
        dey
        bpl -
        lda src
        clc
        adc #40
        sta src
        bcc +
        inc src+1
+       lda dst
        clc
        adc #64
        sta dst
        bcc +
        inc dst+1
+       dex
        bne --
        ldx npods
        lda #100
        sta t0
        dex
-       lda #1
        sta ast,x
        lda #PODHP
        sta ahp,x
        lda t0
        sta atim,x
        sec
        sbc #13
        sta t0
        dex
        bpl -
        lda #8
        jmp sfx2

; ---- the doors slide apart, and there is the core
bopen   dec btim
        beq +
        lda btim
        and #7
        bne ++
        lda btim
        lsr
        lsr
        lsr
        cmp #4
        bcs ++
        eor #3                  ; 0-3: from the middle outwards
doorpair
        sta t0
        lda #19
        sec
        sbc t0
        pha
        jsr doorgone
        pla
        eor #$ff
        clc
        adc #40
; blank one column of the doors, on the screen and in the map
doorgone
        tay
        lda #BLANK
        sta SCREEN+9*40,y
        sta SCREEN+10*40,y
        sta WORLD+9*64,y
        sta WORLD+10*64,y
++      rts
+       lda #3
        jsr doorpair
        ldx #CORESL
        lda #1
        sta ast,x
        lda #2
        sta atype,x
        lda #172
        sta apxl,x
        lda #0
        sta apxh,x
        sta aflash,x
        lda #119
        sta apy,x
        sta key,x
        lda npods               ; tougher every time
        asl
        asl
        adc #24
        sta ahp,x
        lda #30
        sta btim
        inc bossOn
        ldx #9                  ; the beam turns into lightning
-       lda bluecol,x
        sta beamcol,x
        dex
        bpl -
        rts
bluecol !byte 1,14,1,6,14,1,14,6,14,6

; ---- the core
bcore   ldx #CORESL
        lda ast,x
        cmp #1
        beq +
        lda #5                  ; that was the end of it
        sta bossOn
        lda #0
        sta btim
        sta bT
        sta ast,x
        ldx #NP-1
-       sta pst,x
        dex
        bpl -
        lda #$ff
        sta bigal
        rts
+       lda aflash,x
        beq +
        dec aflash,x
+       lda tick
        lsr
        lsr
        tay
        and #1
        clc
        adc #PICS+3
        sta apic,x
        tya
        and #3
        tay
        lda corecol,y
        ldy aflash,x
        beq +
        lda #1
+       sta apcol,x
        lda bT
        beq bcfire
        cmp #LOCK+1             ; the lightning's picture has just been drawn: bend it
        beq jag
        cmp #CHARGE+1
        bcc +
        lda tick                ; and keep it moving
        lsr
        bcs +
        jsr drawfull
        jsr jag
        jmp drawtop
+       rts
bcfire  lda mode
        cmp #1
        bne +
        dec btim
        bne +
        lda #26                 ; not long until the next one
        sta btim
        lda #LOCK-1
        sta bT
        stx beamer
        lda #11
        jmp sfx2
+       rts
corecol !byte 14,3,14,6

jag     jsr random              ; push each line of the picture sideways by a zigzag
        and #15
        sta t0
        ldx #0
jagrow  lda t0
        inc t0
        and #15
        tay
        lda zig,y
        beq jagnext
        tay
        lda bc0                 ; (away from the edge it starts at)
        cmp #8
        bcs jagleft
-       lsr BEAMB,x
        ror BEAMB+1,x
        ror BEAMB+2,x
        dey
        bne -
        beq jagnext
jagleft asl BEAMB+2,x
        rol BEAMB+1,x
        rol BEAMB,x
        dey
        bne jagleft
jagnext inx
        inx
        inx
        cpx #63
        bne jagrow
        rts
zig     !byte 0,2,4,5,3,1,0,1,3,5,6,4,2,3,1,0

; ---------------------------------------------------------------- the end of the ship
; First she shudders, breaks up and sinks towards the city, for as long as she screams. Then she
; blows up: a white flash, and rings of colour that go out to all four edges of the screen,
; borders and all, while bits of her come down on the street.
DET     = 140                   ; when
DIETIME = 252                   ; and when it is all over
BARS    = $f000                 ; the colour of each line from 19 on
NBARS   = 160
bdie    lda btim
        cmp #DET-1
        bne +
        lda spst                ; let her finish
        cmp #3
        beq ++
+       inc btim
++      lda #100
        sta invuln
        lda #0
        sta scN
        lda btim
        cmp #DET
        bcc +
        jmp bigbang
+       lda #$fe                ; ---- every explosion double size
        sta bigall
        lda said                ; her last word, as soon as it is ready
        bne +
        lda spwas
        cmp #SCREAM
        bne +
        jsr speak
        bcc +
        inc said
+       jsr shake
        ldy btim                ; the sky flashes, and fades: no faster than once a second
        tya
-       cmp #50
        bcc ++
        sbc #50
        bcs -
++      lsr
        cmp #12
        tax
        lda #0
        bcs +
        lda fade,x
+       ldx skytop+1            ; (the lower sky changes half a picture after the upper: so it
        stx skycol+1            ; must be told a picture later)
        sta skytop+1
        tya
        and #15
        bne +
        lda #13
        jsr sfx2
+       tya
        and #7
        cmp #4
        bne +
        lda #1
        jsr sfx1
+       ldx #NX-1               ; six explosions at once, all over it
bdexp   lda #$ff
        cpx #6
        bcs bdkey
        lda btim
        cmp #1
        beq bdnew
        inc atim,x
        lda atim,x
        cmp #24
        bcc bdold
bdnew   jsr random
        and #15
        sta atim,x
        jsr random
        asl
        lda rndc
        and #$7f
        rol
        sta apxl,x
        lda #0
        rol
        sta apxh,x
        lda btim                ; (they follow her down)
        lsr
        lsr
        sta t0
        jsr random
        and #63
        clc
        adc #46
        adc t0
        sta apy,x
bdold   lda atim,x
        lsr
        lsr
        tay
        clc
        adc #SPR_BOOM
        sta apic,x
        lda bigcol,y
        sta apcol,x
        lda apy,x
bdkey   sta key,x
        dex
        bpl bdexp
        lda #9                  ; the ship falls to pieces
        sta colc
-       jsr random
        and #15
        cmp #14
        bcs +
        tax
        jsr random
        and #63
        cmp #39
        bcs +
        jsr hole
+       dec colc
        bne -
        ldx #2                  ; and sinks, a row at a time
        lda btim
-       cmp sinks,x
        beq +
        dex
        bpl -
        rts
+       lda shipd
        jsr clear_row
        inc shipd
        jmp drawship
sinks   !byte 50,90,120

; ---------------------------------------------------------------- what makes the fight harder
; once a frame, until she dies
extras  lda bossOn
        cmp #2
        bcs +
        rts
+
        jsr boltstep
; ---- earthquakes. First a rumble, then it throws his aim about
        lda qS
        beq qwait
        dec qS
        bne qon
        lda #$10                ; over
        sta skyreg
        lda #$1b
        sta irqtop+1
        bne pods
qon     jsr shake
        lda qS
        and #31
        bne +
        lda #14
        jsr sfx2
        jsr debris
+       lda qS
        cmp #70
        bcs pods
        jsr jolt
        jmp pods
qwait   lda tick
        and #3
        bne pods
        dec qT
        bne pods
        jsr random
        and #127
        ora #64
        sta qT
        lda #110
        sta qS
; ---- one pod at a time has a shield, and it is often the one he is aiming at
pods    lda bossOn
        cmp #2
        bne shoff
        dec shT
        beq shnew
        lda shT
        cmp #100                ; it has flickered for long enough
        bne xret
        lda podw
        sta podsh+1
xret    rts
shnew   lda podw
        bmi +
        lda npods               ; it goes. The next comes sooner when she has more pods
        asl
        asl
        asl
        eor #$ff
        adc #90
        sta shT
shoff   lda #$ff
        sta podw
        sta podsh+1
        rts
+       ldx target
        jsr random
        bpl +
        and #7
        tax
+       lda #1                  ; (try again in the next frame)
        sta shT
        cpx npods
        bcs xret
        cmp ast,x
        bne xret
        stx podw
        lda #125
        sta shT
        rts


hole    pha                     ; row X of her, column A: nothing there any more
        lda rowlo,x             ; (BM and SCREEN both begin on a page)
        sta bgp
        lda rowhi,x
        clc
        adc #(>BM)-(>SCREEN)
        sta bgp+1
        txa
        clc
        adc shipd
        tax
        jsr rowptrs
        pla
        tay
        lda #BLANK
        sta (scr),y
        sta (bgp),y
        rts

bigbang bne +                   ; ---- now
        ldx #0
        lda #BLANK
-       sta SCREEN,x
        sta SCREEN+256,x
        sta SCREEN+680-256,x
        inx
        bne -
        lda #$fc                ; the interrupts: the list gets one long event in place of the
        sta pwhat+6             ; change of sky colour
        lda #15
        sta plist+6
        sta pnone+1
        stx mcone+1             ; no gun sight: the kernel cannot share its lines with sprites
        stx bigall
        stx jetOn
        stx skytop+1
        stx skycol+1
        lda #$1b
        sta irqtop+1
        lda #13
        jsr sfx2
        lda #8
        jsr sfx1
+       lda #20                 ; no shooting either
        sta cooldown
        ldx #0
        stx trT
        stx smreq
        stx sbS
        ldx #NA-1
        lda #$ff
-       sta key,x
        dex
        bpl -
        lda btim
        and #15                 ; bits of her
        cmp #6
        bne ++
        lda btim
        cmp #DIETIME-30
        bcs ++
        jsr debris
++
; ---- how each line looks in the next frame
        lda btim
        sec
        sbc #DET
        cmp #4
        bcs +
        lda #1                  ; all white
        ldx #NBARS
-       sta BARS-1,x
        dex
        bne -
        rts
+       asl                     ; the shockwave has come this far from the middle
        sta t0
        lda #NBARS/2-1
        sta t2
        ldx #0
bbline  txa
        eor #$ff
        sec
        adc t0                  ; this line was hit that long ago
        bcs +
        lda #0
        beq ++
+       lsr
        lsr
        tay
        lda rings,y
++      sta BARS+NBARS/2,x
        ldy t2
        sta BARS,y
        dec t2
        inx
        cpx #NBARS/2
        bne bbline
        lda btim
        cmp #DIETIME
        bcs +
        rts
+       lda #0
        sta colc
-       ldx #2                  ; 3000 points and a shield
        jsr add_score
        inc colc
        lda colc
        cmp #10
        bne -
        lda lives
        cmp #5
        bcs ++
        inc lives
++      jsr hud
        jsr bend
        lda #0
        sta bossOn
        rts
fade    !byte 1,1,7,7,10,8,8,2,2,9,9,0
rings   !byte 1,1,7,7,7,10,10,8,8,2,2,9,9,0,0,0
        !byte 1,3,3,14,14,4,4,6,6,6,0,0,0,0
        !byte 7,10,8,2,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; ---- the kernel: a colour for every line, in the border and out of it. It is the title's bars again:
;      the changes must fall between one line and the next, and every eighth line, once the
;      picture has begun, the VIC takes all but 22 of the cycles.
!macro line {                   ; 22 cycles, from cycle 55
        lda BARS,y
        nop
        nop
        sta $d020               ; cycle 3 of the next line: out of sight
        sta $d021
        iny
        nop
        nop
}
w12     rts                     ; (12 cycles with its jsr)
shock   ldx #10                 ; start at an exact cycle
        jsr waitx
        ldx #11
-       dex
        bne -
        ldy #0
        ldx #30
-       +line                   ; lines 19-50: the top border, and nothing to disturb us
        jsr w12
        jsr w12
        jsr w12
        dex
        bne -
        +line
        jsr w12
        jsr w12
        jsr w12
        nop
        nop
        ldx #16
        +line
        jsr w12
        jsr w12
        jsr w12
        bit $02
shblk   +line                   ; eight lines, the first of them the short one
        !for .n,1,6 {
        +line
        jsr w12
        jsr w12
        jsr w12
        bit $02
        nop
        }
        +line
        jsr w12
        jsr w12
        nop
        nop
        nop
        nop
        dex
        beq +
        jmp shblk
+       lda #0
        nop
        nop
        nop
        nop
        sta $d020
        sta $d021
        sta irqidx              ; it is nearly time for the next one: straight on
        lda #$80
        sta evi
        jmp irqagain

; ---- put everything back. The city is rebuilt after this
bend    ldx #0
        ldy #2
        lda #8
        jsr copies
        ldx #9
-       lda redcol,x
        sta beamcol,x
        dex
        bpl -
        lda #$ff                ; the interrupts, too
        sta pwhat+6
        sta podsh+1
        lda #132
        sta plist+6
        sta pnone+1
        lda #1
        sta mcone+1
        lda #$1b
        sta irqtop+1
        lda #$10
        sta skyreg
        lda #0
        sta bigall
        sta skytop+1
        sta $d020
        sta bT
        ldx #NX-1
-       sta ast,x
        dex
        bpl -
        lda #$ff
        ldx #NX-1
-       sta key,x
        dex
        bpl -
        ldx #16                 ; the sky
--      stx rowc
        jsr rowptrs
        lda wrowlo,x
        sta bgp
        lda wrowhi,x
        sta bgp+1
        ldy #39
-       lda (bgp),y
        sta (scr),y
        ldx rowc
        lda rowcol,x
        sta (clr),y
        dey
        bpl -
        dex
        bpl --
        rts
redcol  !byte 1,7,1,10,1,7,10,2,2,2

; ---------------------------------------------------------------- what to have ready to say
bwave   ldx #SCREAM
        lda bossOn
        cmp #3
        bcs +
        ldx #GAMEOVER
        lda lives
        ora wantT
        beq +
        ldx #$ff
+       stx spneed
        rts

SHBUF   !fill 8
!source "build/bossdata.inc"
!if * > $fdb4 { !error "boss program too long" }
