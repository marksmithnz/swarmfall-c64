; ============================================================================
;  The cargo plane, from wave 4. It drops a shield on a parachute. Shoot that to have it,
;  before it comes down on the roofs or a red ship's beam gets it.
; ============================================================================
JETS    = NX                    ; three places for the plane, and one for the shield
SHD     = NX+3
; once a frame: the plane, and whatever hangs from its parachute
jets    jsr smart
        jsr boltstep
        lda jetOn
        bne jetfly
        lda smreq               ; called for?
        beq +
        dec smreq
        lda #1
        sta jetK
        lda #148                ; the middle of the screen
        bne takeoff
+        lda mode
        cmp #1
        bne jetx
        lda wavesOn
        beq jetx
        lda jetT
        beq jetx
        lda tick
        lsr
        bcs jetx
        dec jetT
        bne jetx
        lda #0
        sta jetK
        jsr random
        and #127
        adc #80
takeoff sta jetDrop             ; where it lets go
        inc jetOn               ; here it comes, from either side
        jsr random
        ldy #2
        ldx #<-72
        lda rnda
        and #1
        sta jetD
        beq +
        ldy #5
        ldx #<360
+       stx jetXl
        cmp #1
        lda #$ff
        bcc +
        lda #1
+       sta jetXh
        ldx #2
-       lda jetpic,y
        sta apic+JETS,x
        lda jetK
        beq +
        lda #4                  ; a dark one for smart bombs
+       eor #15
        sta apcol+JETS,x
        dey
        dex
        bpl -
        lda #14
        jsr sfx2
jetx    jmp shield
jetfly  ldx jetD
        lda jetXl
        clc
        adc jetvl,x
        sta jetXl
        lda jetXh
        adc jetvh,x
        sta jetXh
        bne jetpos              ; time to drop it?
        lda jetDrop
        beq jetpos
        lda jetXl
        cmp jetDrop
        txa
        rol                     ; right-going: 0/1 = not yet/past. Left-going: 2/3 = past/not
        cmp #1
        beq +
        cmp #2
        bne jetpos
+       lda #0
        sta jetDrop
        ldx #SHD
        ldy jetK
        beq +
        ldx #SMB
        sta sbV
        inc sbS
        bne ++
+       lda ast+SHD
        bne jetpos
++      lda jetXl
        clc
        adc #24
        sta apxl,x
        lda #0
        sta aflash,x
        rol
        sta apxh,x
        lda #46
        sta apy,x
        lda #11
        sta apcol+SMB
        lda #SPR_SMART
        sta apic+SMB
        cpx #SMB
        beq jetpos
        lda #1
        sta ast+SHD
        sta ahp+SHD
        jsr random              ; what is on the parachute? Now and then a smart bomb
        cmp #80
        lda #0
        rol
        eor #1
        sta shK
        tax
        lda dropic,x
        sta apic+SHD
        lda dropcol,x
        sta apcol+SHD
jetpos  lda jetXl
        sta t0
        lda jetXh
        sta t1
        ldx #JETS
-       lda t0
        sta apxl,x
        lda t1
        and #1
        sta apxh,x
        ldy #$ff                ; is this piece on the screen?
        lda t1
        beq +
        cmp #1
        bne ++
        lda t0
        cmp #$58
        bcs ++
+       ldy #27                 ; (up in the border)
++      tya
        sta key,x
        lda t0
        clc
        adc #24
        sta t0
        bcc +
        inc t1
+       inx
        cpx #JETS+3
        bne -
        lda jetXh               ; gone?
        ldx jetD
        beq +
        cmp #$ff
        bne shield
        lda jetXl
        cmp #$b8
        bcs shield
        bcc ++
+       cmp #1
        bne shield
        lda jetXl
        cmp #$60
        bcc shield
++      lda #0
        sta jetOn
        lda #$ff
        sta key+JETS
        sta key+JETS+1
        sta key+JETS+2
shield  lda scS                 ; a scuttler, falling? (scuttle.asm)
        cmp #1
        bne +
        cmp ast+SHD
        bne ++
        jmp scfall
++      lda #0                  ; (it was shot down)
        sta scS
+       lda ast+SHD
        bne +
        rts
+       ldx #SHD
        jsr street
        lda ast+SHD
        cmp #1
        beq +
        inc atim+SHD            ; blown up
        lda atim+SHD
        cmp #24
        bcs shgone
        lsr
        lsr
        clc                     ; (or its last picture is the one after it: a red ship)
        adc #SPR_BOOM
        sta apic+SHD
        lda #7
        sta apcol+SHD
        rts
; the parachute is gone: free its place
shgone  lda #0
        sta ast+SHD
        lda #$ff
        sta key+SHD
        rts
+       lda tick
        lsr
        bcs +
        inc apy+SHD
+       lda apy+SHD
        sta key+SHD
        cmp #160                ; down on the roofs
        bcs shlost
        lda tick                ; now and then a red ship with a clear shot goes for it
        and #15
        ora bT
        bne ++
        lda mode
        cmp #1
        bne ++
        ldx #NX-1
-       lda ast,x
        cmp #1
        bne +
        lda atype,x
        cmp #1
        bne +
        jsr canhit
        bcs shoot_it
+       dex
        bpl -
++      rts
shoot_it
        lda #1
        sta bT
        stx beamer
        lda #11
        jmp sfx2
; hit, or down on the roofs: it blows up
shlost  lda #2
        sta ast+SHD
        lda #0
        sta atim+SHD
        lda #2
        jmp sfx1

