;==============================================================================
; VISUALIZATION, command v
; Two effects take turns: lines bouncing around with a trail, and a wave.
; It runs from the main loop, so clock, GPS, Bluetooth and programs go on.
; Commands that change what is shown end it, see blu_rxok. v again switches
; to the other effect. It is not saved: after power-on the saved mode returns
;==============================================================================
.equ vis_f      = 0           ; bit in flag_reg3: visualization is on
.equ VIS_TICKS  = 30          ; time of one frame, x 2 ms
.equ VIS_FRAMES = 400         ; frames until the other effect, about 23 seconds
.equ VIS_TRAIL  = 3           ; lines on the display at the same time

.dseg
vis_fx:     .byte 1           ; 0 = lines, 1 = wave
vis_last:   .byte 1           ; cnt0 at the last frame
vis_cnt:    .byte 2           ; frames left
vis_rnd:    .byte 2           ; random number
; lines, these three in this order
vis_pos:    .byte 4           ; x1, y1, x2, y2
vis_dir:    .byte 4           ; steps for them, signed
vis_hist:   .byte 4*VIS_TRAIL ; last positions, the newest first
; wave: two sines added
vis_phase:  .byte 2
vis_freq:   .byte 2
vis_amp:    .byte 2
.cseg

; Command v: start, or switch to the other effect
vis_exe:
    call send_okbl
    lds temp, flag_reg3
    sbrc temp, vis_f
    jmp vis_exe_next
    sbr temp, 1<<vis_f
    sts flag_reg3, temp
    clr temp
    sts vis_fx, temp
    call vis_start
    jmp mode_chg              ; ends a running program
vis_exe_next:
    call vis_next
    jmp mode_chg

; End it and show the saved mode again
vis_off:
    lds temp, flag_reg3
    cbr temp, 1<<vis_f
    sts flag_reg3, temp
    jmp dsp_restore

vis_next:
    lds temp, vis_fx
    ldi temp2, 1
    eor temp, temp2
    sts vis_fx, temp
; Start values for both effects
vis_start:
    ldi temp, low(VIS_FRAMES)
    sts vis_cnt, temp
    ldi temp, high(VIS_FRAMES)
    sts vis_cnt+1, temp
    lds temp, vis_rnd
    lds temp2, tcnt2
    eor temp, temp2
    lds temp2, cnt0
    add temp, temp2
    ori temp, 1               ; must not be 0
    sts vis_rnd, temp

    ldi yh, high(vis_pos)
    ldi yl, low(vis_pos)
    clr temp5
vis_start_pos:
    call vis_rand
    andi temp, 0x3f           ; x
    sbrc temp5, 0
    andi temp, 0x0f           ; y
    std y+4*2, temp           ; newest line
    std y+4*3, temp           ; the trail starts at the same place
    std y+4*4, temp
    std y+4*5, temp
    std y+4*6, temp
    st y+, temp
    inc temp5
    cpi temp5, 4
    brne vis_start_pos
    ldi temp, 2
    sts vis_dir, temp
    ldi temp, 1
    sts vis_dir+1, temp
    ldi temp, -3
    sts vis_dir+2, temp
    ldi temp, -1
    sts vis_dir+3, temp

    call vis_rand
    andi temp, 0x01
    inc temp                  ; 1 or 2 waves on the display
    sts vis_freq, temp
    call vis_rand
    andi temp, 0x03
    subi temp, -4             ; 4 to 7 waves
    sts vis_freq+1, temp
    ldi temp, 6
    sts vis_amp, temp
    ldi temp, 3
    sts vis_amp+1, temp
    ret

; One frame, if it is time for it
vis_frame:
    lds temp, cnt0            ; counts every 2 ms
    lds temp2, vis_last
    mov temp3, temp
    sub temp3, temp2
    cpi temp3, VIS_TICKS
    brsh vis_frame_go
    ret
vis_frame_go:
    sts vis_last, temp
    lds xl, vis_cnt
    lds xh, vis_cnt+1
    sbiw x, 1
    sts vis_cnt, xl
    sts vis_cnt+1, xh
    brne vis_frame_fx
    call vis_next
vis_frame_fx:
    call clear_display_buffer
    lds temp, vis_fx
    tst temp
    breq vis_lines
    jmp vis_wave

; Effect 0: a line with two bouncing ends, and where it was before
vis_lines:
    ldi xh, high(vis_hist+4*VIS_TRAIL-4)
    ldi xl, low(vis_hist+4*VIS_TRAIL-4)
    ldi yh, high(vis_hist+4*VIS_TRAIL)
    ldi yl, low(vis_hist+4*VIS_TRAIL)
    ldi temp2, 4*VIS_TRAIL-4
vis_lines_old:
    ld temp, -x
    st -y, temp
    dec temp2
    brne vis_lines_old

    ldi yh, high(vis_pos)
    ldi yl, low(vis_pos)
    clr temp5                 ; 0 to 3: x1, y1, x2, y2
vis_move:
    ldi temp6, 63
    sbrc temp5, 0
    ldi temp6, 15
    ld templ, y
    ldd temph, y+4
    add templ, temph
    cp temp6, templ
    brsh vis_move_ok
    ld templ, y               ; at the edge: turn around with a new speed
    call vis_rand
    andi temp, 0x03           ; x: 1 to 4
    sbrc temp5, 0
    andi temp, 0x01           ; y: 1 or 2
    inc temp
    tst temph
    brmi vis_move_dir
    neg temp
vis_move_dir:
    std y+4, temp
vis_move_ok:
    std y+8, templ
    st y+, templ
    inc temp5
    cpi temp5, 4
    brne vis_move

    ldi yh, high(vis_hist)
    ldi yl, low(vis_hist)
    ldi templ, VIS_TRAIL
vis_draw:
    ld x1, y+
    ld y1, y+
    ld x2, y+
    ld y2, y+
    call draw_line_bresenham
    dec templ
    brne vis_draw
    jmp print_buffer

; Effect 1: two moving waves added, their height changes like with music
vis_wave:
    lds temp, vis_phase
    subi temp, -2
    sts vis_phase, temp
    lds temp, vis_phase+1
    subi temp, 3
    sts vis_phase+1, temp
    call vis_rand
    lds temp2, vis_amp
    ldi temp3, 9              ; highest
    call vis_walk
    sts vis_amp, temp2
    call vis_rand
    lds temp2, vis_amp+1
    ldi temp3, 5              ; both together at most 14
    call vis_walk
    sts vis_amp+1, temp2

    lds regl, vis_phase
    lds regh, vis_phase+1
    clr templ                 ; column
vis_wave_col:
    mov temp, regl
    call vis_sin
    lds temp2, vis_amp
    muls temp, temp2
    movw temp5, r0
    mov temp, regh
    call vis_sin
    lds temp2, vis_amp+1
    muls temp, temp2
    add temp5, r0
    adc temp6, r1
    subi temp5, low(-0x0880)  ; + 8.5: the middle, rounded
    sbci temp6, high(-0x0880) ; temp6 = row 1 to 15
    tst templ
    brne vis_wave_join
    mov temph, temp6          ; first column
vis_wave_join:                ; from the last row (temph) to the new one
    mov x0, templ
    mov y0, temph
    call set_pixel
    cp temph, temp6
    breq vis_wave_next
    brlo vis_wave_down
    dec temph
    jmp vis_wave_join
vis_wave_down:
    inc temph
    jmp vis_wave_join
vis_wave_next:
    lds temp, vis_freq
    add regl, temp
    lds temp, vis_freq+1
    add regh, temp
    inc templ
    cpi templ, 64
    brne vis_wave_col
    jmp print_buffer

; temp2 one up or down, decided by temp, in the range 1 to temp3
vis_walk:
    sbrs temp, 0
    jmp vis_walk_down
    cp temp2, temp3
    brsh vis_walk_end
    inc temp2
    ret
vis_walk_down:
    cpi temp2, 2
    brlo vis_walk_end
    dec temp2
vis_walk_end:
    ret

; temp = sine of temp, 64 steps for a full wave, -127 to 127. Uses temp2, Z
vis_sin:
    andi temp, 0x3f
    ldi zl, byte3(vis_sin_tab*2)
    out RAMPZ, zl
    ldi zh, high(vis_sin_tab*2)
    ldi zl, low(vis_sin_tab*2)
    add zl, temp
    clr temp2
    adc zh, temp2
    elpm temp, z
    ret

; temp = random number. Uses temp2 - temp4
vis_rand:
    lds temp2, vis_rnd
    lds temp3, vis_rnd+1
    ldi temp4, 8
vis_rand_bit:
    lsr temp3
    ror temp2
    brcc vis_rand_0
    ldi temp, 0xb4
    eor temp3, temp
vis_rand_0:
    dec temp4
    brne vis_rand_bit
    sts vis_rnd, temp2
    sts vis_rnd+1, temp3
    mov temp, temp2
    ret

vis_sin_tab:
.db 0x00, 0x0c, 0x19, 0x25, 0x31, 0x3c, 0x47, 0x51
.db 0x5a, 0x62, 0x6a, 0x70, 0x75, 0x7a, 0x7d, 0x7e
.db 0x7f, 0x7e, 0x7d, 0x7a, 0x75, 0x70, 0x6a, 0x62
.db 0x5a, 0x51, 0x47, 0x3c, 0x31, 0x25, 0x19, 0x0c
.db 0x00, 0xf4, 0xe7, 0xdb, 0xcf, 0xc4, 0xb9, 0xaf
.db 0xa6, 0x9e, 0x96, 0x90, 0x8b, 0x86, 0x83, 0x82
.db 0x81, 0x82, 0x83, 0x86, 0x8b, 0x90, 0x96, 0x9e
.db 0xa6, 0xaf, 0xb9, 0xc4, 0xcf, 0xdb, 0xe7, 0xf4
