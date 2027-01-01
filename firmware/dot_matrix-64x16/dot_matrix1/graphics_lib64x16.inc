;==============================================================================
; GRAPHICS LIBRARY FOR 64x16 LED MATRIX
; Display: 2 lines × 8 modules × 8 rows (MAX7219/MAX7221)
; Total pixels: 64 wide × 16 tall
; Author: janos and claude
; Created: 2025-12-30
;==============================================================================
/*
.def center_x =r16
.def center_y =r17
.def radius	  =r18

.def x0 = r16
.def x1 = r17
.def x2 = r18

.def y0 = r19
.def y1 = r20
.def y2 = r21

.def temp	=r16
.def temp2	=r17
.def temp3	=r18
.def temp4	=r19
.def temp5	=r20
.def temp6	=r21
.def templ	=r22
.def temph	=r23
.def regl	=r24
.def regh	=r25
.def _xl = r26
.def _xh = r27
.def _yl = r28
.def _yh = r29
.def _zl = r30
.def _zh = r31
*/
;------------------------------------------------------------------------------
; DATA SEGMENT - RAM Buffer
;------------------------------------------------------------------------------
;.dseg
;display_buffer: .byte 128   ; 64×16 pixels = 128 bytes (2 lines × 64 bytes)

;------------------------------------------------------------------------------
; FUNCTION: clear_display_buffer
; Clear entire display buffer (set all pixels to 0)
; Input: None
; Output: None
; Uses: temp, temp2, Z pointer
;------------------------------------------------------------------------------
clear_display_buffer:

    ldi zh, high(display_buffer)
    ldi zl, low(display_buffer)
    ldi temp,0

    ; Clear 128 bytes
    clr temp2
clear_loop:
    st z+, temp
    inc temp2
    cpi temp2, 128
    brne clear_loop

    ret

;------------------------------------------------------------------------------
; FUNCTION: fill_display_buffer
; Fill entire display buffer (set all pixels to 1)
; Input: None
; Output: None
; Uses: temp, temp2, Z pointer
;------------------------------------------------------------------------------
fill_display_buffer:

    ldi zh, high(display_buffer)
    ldi zl, low(display_buffer)
    ldi temp, 0xFF

    clr temp2
fill_loop:
    st z+, temp
    inc temp2
    cpi temp2, 128
    brne fill_loop

    ret

;------------------------------------------------------------------------------
; FUNCTION: set_pixel
; Set a pixel at position (X, Y) to ON
; Input: x0 = X (0-63), y0 = Y (0-15)
; Output: None
; Uses: x0, y0, temp3, temp4, temp5, temp6, Z pointer
;------------------------------------------------------------------------------
set_pixel:
      push x0       ; r16 (also temp)
      push x1       ; r17 (also temp2)
      push x2       ; r18 (also temp3)
      push y0       ; r19 (also temp4)
      push y1       ; r20 (also temp5)
      push y2       ; r21 (also temp6)
      push _zh
      push _zl

    ; Bounds check
    cpi x0, 64
    brsh set_pixel_exit    ; X >= 64, exit
    cpi y0, 16
    brsh set_pixel_exit    ; Y >= 16, exit

    ; Calculate buffer position components:
    ; line = Y / 8 (which line: 0-1)
    ; row = Y % 8 (which row in module: 0-7)
    ; module = X / 8 (which module: 0-7)
    ; bit = X % 8 (which bit: 0-7)

    mov temp3, y0
    lsr temp3
    lsr temp3
    lsr temp3             ; temp3 = line (0-1)

    mov temp4, y0
    andi temp4, 0x07      ; temp4 = row (0-7)

    mov temp5, x0
    lsr temp5
    lsr temp5
    lsr temp5             ; temp5 = module (0-7)

    mov temp6, x0
    andi temp6, 0x07      ; temp6 = bit position (0-7)

    ; Calculate buffer offset = (line × 64) + (row × 8) + module
    ldi _zh, high(display_buffer)
    ldi _zl, low(display_buffer)

    ; Add line × 64
    mov temp, temp3
    lsl temp
    lsl temp
    lsl temp
    lsl temp
    lsl temp
    lsl temp            ; temp = line × 64
    add _zl, temp
    clr temp
    adc _zh, temp

    ; Add row × 8
    mov temp, temp4
    lsl temp
    lsl temp
    lsl temp            ; temp = row × 8
    add _zl, temp
    clr temp
    adc _zh, temp

    ; Add module
    add _zl, temp5
    clr temp
    adc _zh, temp

    ; Create bit mask and set pixel
    ldi temp, 0x80      ; MSB first (leftmost pixel)
    tst temp6
    breq sp_set_bit
sp_shift_bit:
    lsr temp
    dec temp6
    brne sp_shift_bit

sp_set_bit:
    ld temp2, Z
    or temp2, temp
    st Z, temp2

set_pixel_exit:
      pop _zl
      pop _zh
      pop y2        ; r21
      pop y1        ; r20
      pop y0        ; r19
      pop x2        ; r18
      pop x1        ; r17
      pop x0        ; r16

    ret

;------------------------------------------------------------------------------
; FUNCTION: clear_pixel
; Clear a pixel at position (X, Y) to OFF
; Input: x0 = X (0-63), y0 = Y (0-15)
; Output: None
; Uses: x0, y0, temp3, temp4, temp5, temp6, Z pointer
;------------------------------------------------------------------------------
clear_pixel:
      push x0       ; r16 (also temp)
      push x1       ; r17 (also temp2)
      push x2       ; r18 (also temp3)
      push y0       ; r19 (also temp4)
      push y1       ; r20 (also temp5)
      push y2       ; r21 (also temp6)
      push _zh
      push _zl

    ; Bounds check
    cpi x0, 64
    brsh clear_pixel_exit
    cpi y0, 16
    brsh clear_pixel_exit

    ; Same calculation as set_pixel
    mov temp3, y0
    lsr temp3
    lsr temp3
    lsr temp3

    mov temp4, y0
    andi temp4, 0x07

    mov temp5, x0
    lsr temp5
    lsr temp5
    lsr temp5

    mov temp6, x0
    andi temp6, 0x07

    ldi _zh, high(display_buffer)
    ldi _zl, low(display_buffer)

    mov temp, temp3
    lsl temp
    lsl temp
    lsl temp
    lsl temp
    lsl temp
    lsl temp
    add _zl, temp
    clr temp
    adc _zh, temp

    mov temp, temp4
    lsl temp
    lsl temp
    lsl temp
    add _zl, temp
    clr temp
    adc _zh, temp

    add _zl, temp5
    clr temp
    adc _zh, temp

    ldi temp, 0x80
    tst temp6
    breq cp_clear_bit
cp_shift_bit:
    lsr temp
    dec temp6
    brne cp_shift_bit

cp_clear_bit:
    com temp
    ld temp2, Z
    and temp2, temp
    st Z, temp2

clear_pixel_exit:
      pop _zl
      pop _zh
      pop y2        ; r21
      pop y1        ; r20
      pop y0        ; r19
      pop x2        ; r18
      pop x1        ; r17
      pop x0        ; r16
      
    ret

;------------------------------------------------------------------------------
; FUNCTION: draw_hline
; Draw horizontal line from (X1,Y) to (X2,Y)
; Input: x1=X1, y0=Y, x2=X2
; Output: None
;------------------------------------------------------------------------------
  draw_hline:
	  mov x0, x1          ; Copy current X position to x0
      call set_pixel      ; Draw pixel at (x0, y0)

      cp x1, x2 	      ; Have we drawn X2?
      breq dhl_done       ; If yes, we're done

      inc x1	          ; Move to next X
      jmp draw_hline      ; Unconditional jump back

  dhl_done:
      ret

;------------------------------------------------------------------------------
; FUNCTION: draw_vline
; Draw vertical line from (X,Y1) to (X,Y2)
; Input: x0=X, y1=Y1, y2=Y2
; Output: None
;------------------------------------------------------------------------------
  draw_vline:
	  mov y0, y1          ; Copy current Y position to y0
      call set_pixel      ; Draw pixel at (x0, y0)

      cp y1, y2			  ; Have we drawn Y2?
      breq dvl_done       ; If yes, we're done

      inc y1	          ; Move to next Y
      jmp draw_vline      ; Unconditional jump back

  dvl_done:
      ret

;------------------------------------------------------------------------------
; FUNCTION: draw_rect
; Draw rectangle outline from (X1,Y1) to (X2,Y2)
; Input: x1=X1, y1=Y1, x2=X2, y2=Y2
; Output: None
;------------------------------------------------------------------------------
draw_rect:

    ; Top line
    mov y0, y1
	push x1
    call draw_hline
	pop x1

    ; Bottom line
    mov y0, y2
	push x1
    call draw_hline
	pop x1

    ; Left line
    mov x0, x1
	push y1
    call draw_vline
	pop y1

    ; Right line
    mov x0, x2
	push y1
    call draw_vline
	pop y1

    ret

;------------------------------------------------------------------------------
; FUNCTION: draw_rect_filled
; Draw filled rectangle from (X1,Y1) to (X2,Y2)
; Input: x1=X1, y1=Y1, x2=X2, y2=Y2
; Output: None
;------------------------------------------------------------------------------
draw_rect_filled:

drf_row_loop:
    mov y0, y1
	push x1
    call draw_hline
	pop x1

    inc y1
    cp y1, y2
    brlo drf_row_loop

    ret

;------------------------------------------------------------------------------
; FUNCTION: draw_circle
; Draw circle at center (X,Y) with radius R
; Uses Bresenham's circle algorithm (midpoint circle algorithm)
; Input: x0=center_X, x1=center_Y, x2=radius
; Output: None
;
; How it works (simplified):
; 1. Start at point (0, radius) - top of circle
; 2. Calculate next point moving clockwise
; 3. Use "decision parameter" to choose whether to:
;    - Move right (x+1)
;    - Move right and down (x+1, y-1)
; 4. Plot 8 mirror points for each calculated point
; 5. Stop when we've gone 1/8 around the circle (x >= y)
;------------------------------------------------------------------------------
draw_circle:
    push y1
    push y2
    push templ
    push temph

    mov y1, x0             ; Save center X in y1
    mov y2, x1             ; Save center Y in y2
    mov templ, x2          ; Save radius in templ

    clr x2                 ; x = 0
    mov x1, templ          ; y = radius

    ; Calculate initial decision parameter: d = 3 - 2*radius
    mov x0, templ
    lsl x0                 ; 2 * radius
    ldi temph, 3
    sub temph, x0
    ; temph now holds decision parameter

dc_loop:
    ; Plot 8 symmetric points
    ; These represent all 8 octants of the circle

    ; Octant 1: (center_x + x, center_y + y) - lower right
    mov x0, y1
    add x0, x2
    mov y0, y2
    add y0, x1
    call set_pixel

    ; Octant 2: (center_x - x, center_y + y) - lower left
    mov x0, y1
    sub x0, x2
    mov y0, y2
    add y0, x1
    call set_pixel

    ; Octant 3: (center_x + x, center_y - y) - upper right
    mov x0, y1
    add x0, x2
    mov y0, y2
    sub y0, x1
    call set_pixel

    ; Octant 4: (center_x - x, center_y - y) - upper left
    mov x0, y1
    sub x0, x2
    mov y0, y2
    sub y0, x1
    call set_pixel

    ; Octant 5: (center_x + y, center_y + x) - right lower
    mov x0, y1
    add x0, x1
    mov y0, y2
    add y0, x2
    call set_pixel

    ; Octant 6: (center_x - y, center_y + x) - left lower
    mov x0, y1
    sub x0, x1
    mov y0, y2
    add y0, x2
    call set_pixel

    ; Octant 7: (center_x + y, center_y - x) - right upper
    mov x0, y1
    add x0, x1
    mov y0, y2
    sub y0, x2
    call set_pixel

    ; Octant 8: (center_x - y, center_y - x) - left upper
    mov x0, y1
    sub x0, x1
    mov y0, y2
    sub y0, x2
    call set_pixel

    ; Check if we've completed 1/8 of circle
    cp x2, x1
    brsh dc_done

    ; Update decision parameter
    tst temph
    brmi dc_d_negative

dc_d_positive:
    ; Decision > 0: move diagonal (x+1, y-1)
    ; d = d + 4*(x-y) + 10
    mov x0, x2
    sub x0, x1
    lsl x0
    lsl x0              ; x0 = 4*(x-y)
    add temph, x0
    ldi x0, 10
    add temph, x0
    dec x1              ; y = y - 1
    jmp dc_continue

dc_d_negative:
    ; Decision <= 0: move right only (x+1)
    ; d = d + 4*x + 6
    mov x0, x2
    lsl x0
    lsl x0              ; x0 = 4*x
    add temph, x0
    ldi x0, 6
    add temph, x0

dc_continue:
    inc x2              ; x = x + 1
    jmp dc_loop

dc_done:
    pop temph
    pop templ
    pop y2
    pop y1
    ret

;------------------------------------------------------------------------------
; FUNCTION: draw_line_bresenham
; Draw a line from (X1,Y1) to (X2,Y2) at ANY angle
; Uses Bresenham's line algorithm - works for all 8 octants
; Input: x1=X1, y1=Y1, x2=X2, y2=Y2
; Output: None
;
; Register usage:
;   templ = dx
;   temph = dy
;   regl = sx (step X)
;   regh = sy (step Y)
;   x1 = err (error term)
;   y1 = temp for 2*err
;   x0, y0 = current position
;   _xl = X2_end (end point)
;   _xh = Y2_end (end point)
;------------------------------------------------------------------------------
draw_line_bresenham:
    push x1
    push y1
    push templ
    push temph
    push regl
    push regh
    push _xl
    push _xh

    ; Save end points in X pointer registers (not using X pointer here)
    mov _xl, x2         ; X2_end
    mov _xh, y2         ; Y2_end

    ; Calculate dx = abs(X2 - X1)
    mov templ, x2
    sub templ, x1
    brpl dlb_dx_positive
    neg templ
dlb_dx_positive:
    ; templ = dx

    ; Calculate dy = abs(Y2 - Y1)
    mov temph, y2
    sub temph, y1
    brpl dlb_dy_positive
    neg temph
dlb_dy_positive:
    ; temph = dy

    ; Determine step direction for X (sx)
    ldi regl, 1         ; sx = 1
    cp x2, x1           ; if X2 >= X1
    brsh dlb_sx_done
    ldi regl, 0xFF      ; sx = -1
dlb_sx_done:

    ; Determine step direction for Y (sy)
    ldi regh, 1         ; sy = 1
    cp y2, y1           ; if Y2 >= Y1
    brsh dlb_sy_done
    ldi regh, 0xFF      ; sy = -1
dlb_sy_done:

    ; Set current position to start point (before we overwrite x1, y1)
    mov x0, x1
    mov y0, y1

    ; Initialize error term: err = dx - dy (now we can reuse x1)
    mov x1, templ
    sub x1, temph
    ; x1 = err

    ; Determine number of steps: max(dx, dy)
    cp templ, temph
    brsh dlb_dx_longer
    mov y2, temph       ; Use y2 for step counter = dy
    jmp dlb_start
dlb_dx_longer:
    mov y2, templ       ; Use y2 for step counter = dx
dlb_start:

dlb_loop:
    ; Plot current pixel at (x0, y0)
    call set_pixel

    ; Decrement step counter
    dec y2
    brmi dlb_done       ; If counter < 0, we're done

dlb_continue:
    ; Calculate 2*err ONCE for both checks
    mov y1, x1
    lsl y1              ; y1 = 2*err

    ; Check if 2*err > -dy (should we step in X?)
    neg temph           ; -dy
    cp y1, temph
    neg temph           ; restore dy
    brlt dlb_skip_x

    ; Step in X direction
    add x0, regl        ; X = X + sx
    sub x1, temph       ; err = err - dy

dlb_skip_x:
    ; Check if 2*err < dx (should we step in Y?)
    ; Use the SAME y1 (2*err) calculated above, don't recalculate!
    cp y1, templ
    brge dlb_skip_y     ; Use SIGNED comparison (brge not brsh)

    ; Step in Y direction
    add y0, regh        ; Y = Y + sy
    add x1, templ       ; err = err + dx

dlb_skip_y:
    jmp dlb_loop

dlb_done:
    pop _xh
    pop _xl
    pop regh
    pop regl
    pop temph
    pop templ
    pop y1
    pop x1
    ret
/*
  Usage:
  ldi x1, 10      ; X1
  ldi y1, 5       ; Y1
  ldi x2, 50      ; X2
  ldi y2, 14      ; Y2
  call draw_line_bresenham
*/

;------------------------------------------------------------------------------
; FUNCTION: print_buffer
; Send display buffer to MAX7219 modules
; Input: None
; Output: None
; Uses: temp, temp2, temp3, temp4, Z pointer
;------------------------------------------------------------------------------
print_buffer:

    ldi zh, high(display_buffer)
    ldi zl, low(display_buffer)
    lds temp4, dsp_invreg

    ; Line 1 (rows 0-7, 8 modules)
    ldi temp, 1
pb_ln1_loop:
    sts max7291_adr, temp
    clr temp3
pb_l1:
    ld temp2, z+
    sbrc temp4, logo_i
    com temp2
    sts max7291_data, temp2
    call send_16b
    inc temp3
    cpi temp3, 8        ; 8 modules (not 16!)
    brne pb_l1
    call ln1_en
    inc temp
    cpi temp, 9
    brne pb_ln1_loop

    ; Line 2 (rows 8-15, 8 modules)
    ldi temp, 1
pb_ln2_loop:
    sts max7291_adr, temp
    clr temp3
pb_l2:
    ld temp2, z+
    sbrc temp4, logo_i
    com temp2
    sts max7291_data, temp2
    call send_16b
    inc temp3
    cpi temp3, 8        ; 8 modules (not 16!)
    brne pb_l2
    call ln2_en
    inc temp
    cpi temp, 9
    brne pb_ln2_loop

    ret

;------------------------------------------------------------------------------
; FUNCTION: intro
; Start animation, about 2 seconds: rings spread from the center, then a bar
; sweeps from left to right and leaves the text behind it
; Input: None
; Output: None
; Uses: temp - temp6, templ, temph, regl, regh, X, Y, Z, ln_dstr
;------------------------------------------------------------------------------
intro:
    ; Rings: two circles per frame, radius 1 to 31
    ldi temp5, 1
intro_ring:
    call clear_display_buffer
    ldi x0, 32
    ldi x1, 8
    mov x2, temp5
    call draw_circle
    ldi x0, 32
    ldi x1, 8
    mov x2, temp5
    lsr x2                ; second ring, half the radius
    call draw_circle
    call print_buffer
    delayms20 2
    subi temp5, -2
    cpi temp5, 33
    brlo intro_ring

    ; Load the 16 characters into ln_dstr (8 bytes each, line 1 then line 2)
    ldi yh, high(ln_dstr)
    ldi yl, low(ln_dstr)
    ldi zh, high(intro_text*2)
    ldi zl, low(intro_text*2)
    ldi temp5, 16
intro_load:
    ldi temp, byte3(intro_text*2)
    out RAMPZ, temp
    elpm temp2, z+
    push zh
    push zl
    call load_memstr8x8
    pop zl
    pop zh
    dec temp5
    brne intro_load

    ; Sweep: temp5 = column of the bar
    clr temp5
intro_sweep:
    call intro_frame
    call print_buffer
    delayms20 1
    subi temp5, -2
    cpi temp5, 66
    brlo intro_sweep
    delayms20 25

    ; print_str16 expects an empty ln_dstr
    ldi yh, high(ln_dstr)
    ldi yl, low(ln_dstr)
    ldi temp2, 128
    clr temp
intro_clr:
    st y+, temp
    dec temp2
    brne intro_clr
    ret

; One frame: text left of column temp5, the bar at temp5, nothing to the right
intro_frame:
    ldi zh, high(display_buffer)
    ldi zl, low(display_buffer)
    ldi yh, high(ln_dstr)
    ldi yl, low(ln_dstr)
    ldi temp6, 16         ; 16 pixel rows
intro_row:
    movw xl, yl
    mov templ, temp5      ; columns to show, counted from this module
    ldi temph, 8          ; 8 modules
intro_mod:
    ld temp, x
    adiw x, 8
    cpi templ, 8
    brsh intro_full       ; bar is further right: whole byte
    ldi temp2, 0xff       ; pixels from the bar on
    ldi temp3, 0x80       ; the bar
    mov temp4, templ
    tst temp4
    breq intro_mask
intro_shift:
    lsr temp2
    lsr temp3
    dec temp4
    brne intro_shift
intro_mask:
    com temp2
    and temp, temp2
    or temp, temp3
    st z+, temp
    dec temph
    breq intro_next
    clr temp              ; modules right of the bar stay empty
intro_empty:
    st z+, temp
    dec temph
    brne intro_empty
    jmp intro_next
intro_full:
    st z+, temp
    subi templ, 8
    dec temph
    brne intro_mod
intro_next:
    adiw y, 1
    cpi temp6, 9          ; after row 8 go on with line 2
    brne intro_same
    adiw y, 56
intro_same:
    dec temp6
    brne intro_row
    ret

; 2 x 8 characters, keep the version the same as in table_bluver
intro_text:
.db "LED  1.9 Display"

;==============================================================================
; USAGE EXAMPLE
;==============================================================================
/*
; Include this file in your main.asm:
; .include "graphics_lib64x16.inc"

demo_graphics:
    ; Clear screen
    call clear_display_buffer

    ; Draw a small rectangle outline
    ldi r16, 5          ; X1
    ldi r17, 2          ; Y1
    ldi r18, 25         ; X2
    ldi r19, 12         ; Y2
    call draw_rect

    ; Draw a filled rectangle
    ldi r16, 30         ; X1
    ldi r17, 2          ; Y1
    ldi r18, 45         ; X2
    ldi r19, 10         ; Y2
    call draw_rect_filled

    ; Draw a small circle
    ldi r16, 52         ; Center X
    ldi r17, 8          ; Center Y
    ldi r18, 6          ; Radius
    call draw_circle

    ; Draw corner pixels
    ldi r16, 0
    ldi r17, 0
    call set_pixel

    ldi r16, 63
    ldi r17, 15
    call set_pixel

    ; Send to display
    call print_buffer

    ret
*/
