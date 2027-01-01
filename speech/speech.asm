; ============================================================================
;  THE ALIENS' VOICE: a phoneme synthesiser for the 6502.    SPEECH.txt explains it from
;  the beginning; this is the short version.
;
;  Nothing here is a recording. A line is a string of phonemes ("F 'IH L TH IY"), and each
;  phoneme is eleven small numbers:
;     phf1 phf2 phf3   the pitches of the three resonances of the mouth, the FORMANTS
;     pha12 pha3n      how strong each is, and how much hiss there is, four bits each
;     phfn  phflg      the pitch of the hiss, how often it flips, and how fast to glide here
;     phdur            how long it lasts, in frames of 48 samples
;  mkspeech.py writes those tables, and the lines themselves, from the lists at its top.
;
;     phonemes -> spframe (124 times a second: move the mouth a little)
;              -> sample  (5935 times a second: three waves + hiss, 4 bits)
;              -> 4K of RAM at $d000, round and round
;              -> nmihigh / nmilow (timer interrupts) -> $d418, the SID's volume
;
;  Making a sample takes longer than playing it, so a line is prepared beforehand, in the
;  time the game would spend waiting for the beam. The 4K holds 1.4 seconds; for a longer
;  line, talking starts when it is full and the rest is worked out on the way.
;  speech/voice.py is an exact model of this code: same tables, same samples.
; ============================================================================
; ---- called over and over while the game waits for the next frame
; WHAT STAGE ARE WE AT? spst: 0 silent, 1 preparing a line, 2 ready to speak, 3 speaking.
; This is called over and over while the game has nothing better to do, and must not take
; long: it makes two samples and goes back to see whether the next frame has begun.
; spw is where it is writing in the 4K, spr where the interrupt is reading.
spidle  lda spst
        bne +
        jmp sprest
+       cmp #3
        beq +
        lda spwas               ; is this still the right one to have ready?
        cmp spneed
        bne spbegin
+       lda spmake
        bne +
        jmp spqueue
+       lda spst                ; room for more? (Up to the last few bytes, or if it is
        cmp #3                  ; speaking, to within a page of what is being spoken)
        beq +
        lda spr+1
        sec
        sbc spw+1
        tax
        lda spr+2
        sbc spw+2
        and #15
        bne sproom
        cpx #0                  ; (nothing there yet)
        beq sproom
        cpx #16
        bcc spfull
        bcs sproom
+       lda spw+2
        sec
        sbc spr+2
        and #15
        cmp #15
        beq spfull
sproom  ldx #1                  ; two samples a call, but more when nothing is urgent
        lda mode
        cmp #2
        bne +
        ldx #6
+       stx spn
        jmp sprender
spfull  lda spst
        cmp #1
        bne +
        inc spst
+       rts

; BEGIN A LINE. spneed says which: a number, or $ff for any taunt. Everything goes back to its
; starting value: oscillators at 0, silence, and the mouth already in its first position.
spbegin ldy #0                  ; start afresh
        sty spq
        sty spw+1
        sty spr+1
        sty spend+1
        lda #$d0
        sta spw+2
        sta spr+2
        sta spendh+1
        lda #1
        sta spst
        lda spneed
        sta spwas
        bpl sppick
        jsr random              ; pick any, never the same twice running
        and #3
        sec
        adc spphr
        cmp #NTAUNT
        bcc sppick
        sbc #NTAUNT
sppick  sta spphr               ; A = which one
        tax
        lda saylo,x
        sta spsay+1
        lda sayhi,x
        sta spsay+2
        ldy #50                 ; and a pitch: 50 = squeaky, 65 = deep
        cpx #LAUGH
        bcc +
        ldy #42                 ; the laugh starts high, and falls as it goes round
        beq +
        ldy #33                 ; the scream starts higher still
+       sty sppitch
        jsr random
        and #15
        clc
        adc sppitch
        sta sppitch
        ldy #0
        sty spp
        sty spd
        sty spf
        sty spfr
        sty spamp
        sty spamp+1
        sty spamp+2
        sty p1+1
        sty p2+1
        sty p3+1
        sty pn+1
        lda #1
        sta spper
        sta spfl
        lda #2
        sta spstage
        lda #$5a
        sta sprnd
        jsr spfetch             ; start with the mouth in the first position
        and #$7f
        tax
        lda phf1,x
        sta spcur
        lda phf2,x
        sta spcur+1
        lda phf3,x
        sta spcur+2
        lda #1
        sta spmake
        rts
; the next phoneme of the line (the address is written in by sppick)
spfetch ldy spp
spsay   lda $ffff,y
        rts

; A line is finished. Some follow each other without a gap, so go straight on to the next.
spqueue jsr spfull              ; this one is complete. The last words come in threes, so
        lda spq                 ; start on the next at once, behind it
        bne +
        lda spphr
        cmp #GAMEOVER
        bcc +
        beq spinsult
        cmp #LAUGH
        bcs +
        lda #LAUGH
        bne spnew
+       rts
spinsult
        jsr random              ; an insult, not the same as last time
        lsr
        lda lastins
        and #3
        adc #1
        cmp #NINSULT
        bcc +
        sbc #NINSULT
+       sta lastins
        clc
        adc #INSULT
spnew   inc spq
        jmp sppick

; Nothing is being said: line up the next one, ready for when it is wanted.
sprest  lda spwas               ; silent. Is there another line waiting behind the last?
        cmp spneed
        bne +
        cmp #DIE                ; the kamikaze's scream fits the 4K, so it is all still there:
        bne spr1                ; it only has to be wound back
        lda #0
        sta spr+1
        lda #$d0
        sta spr+2
        lda #2
        sta spst
        rts
spr1
        lda spq
        bne ++
        lda spphr               ; (it may end before the next has been begun)
        cmp #GAMEOVER
        bcc +
        cmp #LAUGH
        bcs +
        jsr spqueue
        jmp ++
+       jmp spbegin
++      lda spw+1
        sta spend+1
        lda spw+2
        sta spendh+1
        lda #0
        sta spq
        inc spst
        rts

; MAKE TWO SAMPLES and put them in the 4K as one byte. That RAM is at $d000, underneath the
; I/O chips, so the chips must be switched out for the write. The playing interrupt needs them
; in, so it is held off for those few cycles.
sprender
        lda spfr
        bne +
        jsr spframe
        bcs spdone
+       jsr sample              ; the first of a pair goes in the high half, as the
        asl                     ; interrupts play that first
        asl
        asl
        asl
        sta splow
        jsr sample
        ora splow
        ldy spst
        sei
        cpy #3                  ; if it is speaking already, hold back its interrupt:
        bne +                   ; that needs the I/O chips to be there
        ldx #1
        stx $dd0d
        nop
        nop
        nop
+       ldx #$34                ; the RAM under the I/O chips
        stx $01
spw     sta $d000
        inx
        stx $01
        inc spw+1
        bne ++
        inc spw+2
        lda spw+2
        cmp #$e0                ; round and round the 4K
        bne ++
        lda #$d0
        sta spw+2
++      lda spq                 ; (the end of the line being spoken stays put if this
        bne +                   ; is the next one)
        lda spw+2
        sta spendh+1
        lda spw+1
        sta spend+1
+       cpy #3
        bne +
        jsr spon
+       cli
        dec spn
        bne sprender
        rts
spdone  lda #0
        sta spmake
        rts

; ---- one sample, 0-15
; ONE SAMPLE. The vocal cords open and close about 100 times a second. Each time (every spT0
; samples) all three waves start again from 0 at full strength; then they fade in two steps.
; That ringing after each click is what a formant is. spper counts down to the next click.
sample  dec spfr
        dec spper
        bne +
        lda spT0                ; a new pulse
        sta spper
        lda #0
        sta p1+1
        sta p2+1
        sta p3+1
        jsr spstrong
        jmp p1
+       lda spper
        cmp #32
        bne +
        lda #1
        jsr spstrong
        jmp p1
+       cmp #14
        bne p1
        lda #2
        jsr spstrong
; Each wave: add its speed to its phase, look up the sine (0-15, in the high half of the byte),
; put the loudness in the low half, and one more look-up multiplies the two. A 6502 cannot
; multiply, but it can look things up in 4 cycles. The operands at si1, a1 and so on are
; written in by spframe and setamps, which is faster than keeping them in variables.
p1      lda #0                  ; first formant
        clc
si1     adc #0
        sta p1+1
        tax
        lda sinhi,x
a1      ora #0
        tay
p2      lda #0                  ; second
        clc
si2     adc #0
        sta p2+1
        tax
        lda sinhi,x
a2      ora #0
        tax
        lda multab,x
        clc
        adc multab,y
        sta spv
p3      lda #0                  ; third
        clc
si3     adc #0
        sta p3+1
        tax
        lda sinhi,x
a3      ora #0
        tax
        lda multab,x
        clc
        adc spv
        ldx an+1
        bne +
        tax                     ; louder than 4 bits can hold is clipped: it suits them
        lda cliptab,x
        rts
+       sta spv
; The hiss of S, F, SH and K: one more wave, turned upside down at random moments (a shift
; register gives the random bits). That smears it over a band of frequencies round fn.
pn      lda #0                  ; hiss: a wave that flips over at random
        clc
fn      adc #0
        sta pn+1
        dec spfl
        bne +
flip    lda #1
        sta spfl
        lsr sprnd
        bcc +
        lda sprnd
        eor #$b8
        sta sprnd
        lda pn+1
        eor #$80
        sta pn+1
+       ldx pn+1
        lda sinhi,x
an      ora #0
        tax
        lda multab,x
        clc
        adc spv
        tax
        lda cliptab,x
        rts

; How loud each wave is at this point of the pulse: whole, half, then a quarter
spstrong                        ; strengths fall away through each pulse: A = 0, 1, 2
        sta spstage
setamps ldx spstage
        lda spamp
        ldy spamp+1
        cpx #1
        bcc spa0
        beq spa1
        lsr
        lsr
        sta a1+1
        tya
        lsr
        lsr
        sta a2+1
        lda spamp+2
        lsr
        lsr
        sta a3+1
        rts
spa0    sta a1+1
        sty a2+1
        lda spamp+2
        sta a3+1
        rts
spa1    lsr
        sta a1+1
        tya
        lsr
        sta a2+1
        lda spamp+2
        lsr
        sta a3+1
        rts

; ---- every 48 samples: move the mouth towards the next position. Carry set = finished
; MOVE THE MOUTH, every 48 samples (8 thousandths of a second). It never jumps from one phoneme
; to the next: the three pitches go part of the remaining way each time and the strengths go
; up or down by at most 4. That sliding matters as much as the phonemes themselves: the ear
; uses it to tell B from D from G.
spframe lda spd
        bne spsame
        jsr spfetch
        cmp #$ff
        bne +
        sec
        rts
+       inc spp
        cmp #PHHH               ; the last HA of the laugh is where it will go round from
        bne +
        ldx spphr
        cpx #LAUGH
        bne +
        ldx spw+1
        stx sploop
        ldx spw+2
        stx sploop+1
+       tay                     ; bit 7 = stressed: 3/8 longer
        and #$7f
        sta spph
        tax
        lda phdur,x
        sta spd
        tya
        bpl spsame
        lda spd
        lsr
        lsr
        sta t0
        lsr
        clc
        adc t0
        adc spd
        sta spd
spsame  dec spd
        ldx spph
        lda phflg,x
        and #15
        sta flip+1
        lda phflg,x
        lsr
        lsr
        lsr
        lsr
        sta spg
        lda phf1,x
        ldy #0
        jsr spglide
        lda phf2,x
        iny
        jsr spglide
        lda phf3,x
        iny
        jsr spglide
        lda pha12,x
        and #15
        ldy #0
        jsr spswell
        lda pha12,x
        lsr
        lsr
        lsr
        lsr
        iny
        jsr spswell
        lda pha3n,x
        and #15
        iny
        jsr spswell
        lda pha3n,x
        lsr
        lsr
        lsr
        lsr
        sta an+1
        lda phfn,x
        sta fn+1
        inc spf                 ; the voice drops slightly as it goes
        lda spf
        ldx spphr
        cpx #SCREAM
        beq +                   ; (and plunges)
        lsr
        lsr
        lsr
+       lsr
        lsr
        clc
        adc sppitch
        sta spT0
        lda spcur
        lsr
        sta si1+1
        lda spcur+1
        lsr
        sta si2+1
        lda spcur+2
        lsr
        sta si3+1
        jsr setamps
        lda #48
        sta spfr
        clc
        rts

; pitch: go all, half or a quarter of the way there (spg = 0, 1, 2)
spglide sec                     ; formant Y moves towards A. Keeps X, Y
        sbc spcur,y
        beq spgx
        bcs +
        eor #$ff
        adc #1
        jsr spstep
        eor #$ff
        sec
        adc spcur,y
        sta spcur,y
spgx    rts
+       jsr spstep
        clc
        adc spcur,y
        sta spcur,y
        rts
spstep  sta t0                  ; A = distance / 1, 2 or 4, rounded up
        lda spg
        beq spg0
        cmp #1
        beq spg1
        lda t0
        clc
        adc #3
        lsr
        lsr
        rts
spg1    lda t0
        clc
        adc #1
        lsr
        rts
spg0    lda t0
        rts

; strength: go up or down by at most 4, or at once if spg = 0, for the snap of P, T and K
spswell sec                     ; strength Y moves towards A, at most 4 at a time
        sbc spamp,y
        beq spgx
        bcs spsup
        eor #$ff
        adc #1
        jsr sp4
        eor #$ff
        sec
        adc spamp,y
        sta spamp,y
        rts
spsup   jsr sp4
        clc
        adc spamp,y
        sta spamp,y
        rts
sp4     sta t0
        lda spg
        beq spg0
        lda t0
        cmp #4
        bcc +
        lda #4
+       rts

; ---- say what has been prepared. Carry set if it was ready
; START TALKING, if a line is ready. The SID has no way to play a sample. But its volume
; register ($d418) scales whatever is coming out, so if a steady level is coming out,
; writing numbers 0-15 there draws a wave. Voices 2 and 3 give that level: pulse wave with the
; test bit on, held at full. (See CREDITS.txt: this is the trick in C=Hacking 20.)
; CIA timer 2A then interrupts every 166 cycles: 5935 samples a second.
speak   lda spst
        cmp #2
        clc
        bne +
        inc spst
        ldx #0                  ; the laugh goes round and round
        lda spphr
        cmp #LAUGH
        bne spha
        lda spq
        bne spha
        ldx #HAS
spha    stx spreps
        lda #8
        sta splov+1
        sta sphiv+1
        ldx #1                  ; voices 2 and 3 give the SID a steady level to
-       ldy voff+1,x            ; turn up and down (the later 8580 needs that)
        lda #$00
        sta $d405,y
        lda #$f0
        sta $d406,y
        lda #$49
        sta $d404,y
        dex
        bpl -
        lda #<nmilow
        sta $fffa
        lda #>nmilow
        sta $fffb
        lda #165                ; every 166 cycles: 5935 a second
        sta sptim
        sta $dd04
        lda #0
        sta $dd05
        lda #$7f
        sta $dd0d
        lda $dd0d
        lda #$81
        sta $dd0d
        lda #$11
        sta $dd0e
        sec
+       rts

; THE INTERRUPTS. nmihigh plays the sample in the top half of a byte, nmilow the one in the
; bottom half, and then fetches the next byte and puts its two samples straight into the two
; "lda #" instructions (sphiv, splov), so that each sample goes out first thing and on time.
; Together they take 40% of the processor while somebody is talking. That is why the aliens
; only talk when there are few ships in the sky (QUIET in swarmfall.asm).
        !if <* > 225 { !align 255,0 }
nmihigh pha                     ; these two take turns. When the VIC is busy the next one
sphiv   lda #8                  ; may arrive before nmilow is finished, so it says early
        sta $d418               ; on whose turn that will be, and all is kept on the stack
        lda $dd0d
        lda #<nmilow
        sta $fffa
        pla
        rti
nmilow  pha
splov   lda #8
        sta $d418
        lda $dd0d
        lda #<nmihigh
        sta $fffa
        lda spr+1               ; caught up with the end?
spend   cmp #0
        bne +
        lda spr+2
spendh  cmp #$d0
        beq spempty
+       dec $01                 ; the RAM under the I/O chips
spr     lda $d000
        inc $01
        sta splob+1
        and #15
        sta splov+1
splob   lda #0
        lsr
        lsr
        lsr
        lsr
        sta sphiv+1
        inc spr+1
        bne spnext
        inc spr+2
        lda spr+2
        cmp #$e0
        bne spnext
        lda #$d0
        sta spr+2
spnext  pla
        rti
spempty lda spq                 ; finished, or is it only that the next bit is late?
        bne +
        lda spmake
        beq +
 !ifdef DEBUG { inc $02fd }
        bne spnext
+       lda spreps              ; another HA, slower and deeper?
        beq +
        dec spreps
        lda sploop
        sta spr+1
        lda sploop+1
        sta spr+2
        lda sptim
        clc
        adc #9
        sta sptim
        sta $dd04
        bne spnext
+       lda #0
        sta $dd0e
        sta spst
        lda #$7f
        sta $dd0d
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        lda #15
        sta $d418
        sta spoff
        bne spnext
!if >nmilow != >nmihigh { !error "both speech interrupts must be in one page" }
