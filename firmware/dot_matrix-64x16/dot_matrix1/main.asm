;
; dot_matrix1.asm
;
; Created: 18-Dec-22 10:49:34
; Author : janos
;
.include "m1284def.inc" ; 20 Mhz crystal osc. 
.include "reg_def.inc"
.dseg
.org sram_start
flag_reg0:	.byte 1
flag_reg1:	.byte 1
flag_reg2:	.byte 1
flag_reg3:	.byte 1
flag_reg4:	.byte 1
ble_cnt:	.byte 1
demo_cnt:	.byte 2
demo_cntm:	.byte 1
cnt0:		.byte 2
cnt1:		.byte 2
cnt2:		.byte 1
cnt3:		.byte 1
mem_save1:	.byte 1
mem_save2:	.byte 1
mem_save3:	.byte 1
mem_save4:	.byte 1
p1_spd:		.byte 1
p1_cntd:	.byte 1
p2_spd:		.byte 1
p2_cntd:	.byte 1
p3_spd:		.byte 1
p3_cntd:	.byte 1
p4_spd:		.byte 1
p4_cntd:	.byte 1
prg00_cnt:  .byte 1
lnef_cnt:	.byte 1
_sec:		.byte 1
sec_bcd:	.byte 2
_min:		.byte 1
min_bcd:	.byte 2
_hour:		.byte 1
hour_bcd:	.byte 2
day:		.byte 1
wday:		.byte 1
day_bcd:	.byte 2
month:		.byte 1
month_bcd:	.byte 2
year:		.byte 2
year_bcd:	.byte 2
temp_sec:		.byte 1
temp_min:		.byte 1
temp_hour:		.byte 1
temp_day:		.byte 2
temp_month:		.byte 2
temp_year:		.byte 2
sum:			.byte 1
gps_char:		.byte 1
gps_buf:		.byte 80
gps_ptrl:		.byte 1
gps_ptrh:		.byte 1
gps_udr:		.byte 1
bluerr_cnt:		.byte 1
s18_lsb:		.byte 1
s18_msb:		.byte 1
temp_str:		.byte 8

blu_bufp:		.byte 2
blu_udr:		.byte 1
blu_temp:		.byte 1
blu_buf:		.byte 226
blutx1_buf:		.byte 264
blutx1_ptr:		.byte 2
dsp_i:			.byte 1
dsp_s8reg:		.byte 1
dsp_s8regr:		.byte 1
dsp_t8reg:		.byte 1
dsp_st16reg0:	.byte 1
dsp_st16reg1:	.byte 1
dsp_st16reg2:	.byte 1
dsp_datereg:	.byte 1
dsp_tempreg:	.byte 1
dsp_clkreg:		.byte 1
dsp_speedreg:	.byte 1
dsp_16reg:		.byte 1
dsp_8reg:		.byte 1
dsp_effreg:		.byte 1
dsp_invreg:		.byte 1

data_64byte:	.byte 64
ln16x32_ptr:	.byte 2

data_32byte:	.byte 32
lnu_ptr:		.byte 2
lnm_ptr:		.byte 2
lnd_ptr:		.byte 2

data_8byte:		.byte 8
ln_str:			.byte 16
ln_dstr:		.byte 128
ln_dstr16:		.byte 256
ln_char:		.byte 1

max7291_adr:	.byte 1
max7291_data:	.byte 1

;ln1_textp:		.byte 2
ln1_ptr:		.byte 2
ln1_cnt :		.byte 2
ln1_speed:		.byte 1
ln1_speedc:		.byte 1

;ln2_textp:		.byte 2
ln2_ptr:		.byte 2
ln2_cnt :		.byte 2
ln2_speed:		.byte 1
ln2_speedc:		.byte 1

;ln3_textp:		.byte 2
ln3_ptr:		.byte 2
ln3_cnt :		.byte 2
ln3_speed:		.byte 1
ln3_speedc:		.byte 1

;ln4_textp:		.byte 2
ln4_ptr:		.byte 2
ln4_cnt :		.byte 2
ln4_speed:		.byte 1
ln4_speedc:		.byte 1

;ln5_textp:		.byte 2
ln5_ptr:		.byte 2
ln5_cnt :		.byte 2
ln5_speed:		.byte 1
ln5_speedc:		.byte 1

;ln6_textp:		.byte 2
ln6_ptr:		.byte 2
ln6_cnt :		.byte 2
ln6_speed:		.byte 1
ln6_speedc:		.byte 1

ln1_text:		.byte 1024
ln1_textch:		.byte 201
ln1_textrch:	.byte 201
ln2_text:		.byte 1024
ln2_textch:		.byte 201
ln2_textrch:	.byte 201
ln3_text:		.byte 1024
ln3_textch:		.byte 201
ln3_textrch:	.byte 201
ln4_text:		.byte 1024
ln4_textch:		.byte 201
ln4_textrch:	.byte 201
ln5_text:		.byte 1024
ln5_textch:		.byte 201
ln5_textrch:	.byte 201
ln6_text:		.byte 1024
ln6_textch:		.byte 201
ln6_textrch:	.byte 201

p1_txt:			.byte 201
p2_txt:			.byte 201
p3_txt:			.byte 201
p4_txt:			.byte 201

display_buffer: .byte 128

.MACRO delayms20 
push temp
	ldi temp,@0
delay_loopms:
	call wait_20ms
	dec temp
	tst temp
brne delay_loopms
pop temp
.ENDMACRO

.MACRO delay 
push temp
	ldi temp,@0
delay_loops:
	call wait_1000ms
	dec temp
	tst temp
brne delay_loops
pop temp
.ENDMACRO

.cseg
.org 0x0000 					
jmp RESET 
;jmp INT0 ; IRQ0  
;jmp INT1 ; IRQ1  
;jmp INT2 ; IRQ2 
;jmp PCINT0 ; PCINT0 
;jmp PCINT1 ; PCINT1 
;jmp PCINT2 ; PCINT2  
;jmp PCINT3 ; PCINT3 
;jmp WDT ; Watchdog Timeout 
;jmp TIM2_COMPA ; Timer2 CompareA 
;jmp TIM2_COMPB ; Timer2 CompareB  
.org OVF2addr
jmp TIM2_OVF ; Timer2 Overflow  
;jmp TIM1_CAPT ; Timer1 Capture 
;jmp TIM1_COMPA ; Timer1 CompareA 
;jmp TIM1_COMPB ; Timer1 CompareB 
;jmp TIM1_OVF ; Timer1 Overflow 
;.org 0x0020
;jmp TIM0_COMPA ; Timer0 CompareA 
;.org 0x0022
;jmp TIM0_COMPB ; Timer0 CompareB  
;.org 0x0024
;jmp TIM0_OVF ; Timer0 Overflow  
;jmp SPI_STC ; SPI Transfer Complete 
.org URXC0addr
jmp USART0_RXC ; USART0 RX Complete 
;jmp USART0_UDRE ; USART0,UDR Empty 
;.org 0x002A 
;jmp USART0_TXC ; USART0 TX Complete 
;jmp ANA_COMP ; Analog Comparator  
;jmp ADC ; ADC Conversion Complete  
;jmp EE_RDY ; EEPROM Ready 
;jmp TWI ; two-wire Serial 
;jmp SPM_RDY ; SPM Ready  
.org URXC1addr
jmp USART1_RXC ; USART1 RX Complete  
.org UDRE1addr
jmp USART1_UDRE ; USART1,UDR Empty 
.org UTXC1addr
jmp USART1_TXC ; USART1 TX Complete  
;jmp TIM3_CAPT ; Timer3 Capture(1)  
;jmp TIM3_COMPA ; Timer3 Compare(1) 
;jmp TIM3_COMPB ; Timer3 CompareB(1)
;jmp TIM3_OVF ; Timer3 Overflow(1) 
;********************* mcu stack init
reset:
;*********************
; Reset Watchdog Timer
wdr
; Clear WDRF in MCUSR
in r16, MCUSR
andi r16, ~(1<<WDRF)
out MCUSR, r16
; Write logical one to WDCE and WDE
; Keep old prescaler setting to prevent unintentional time-out
lds r16, WDTCSR
ori r16, (1<<WDCE) | (1<<WDE)
sts WDTCSR, r16
; Turn off WDT
ldi r16, (0<<WDE)
sts WDTCSR, r16
;*********************
clr temp
ldi yl,low(sram_start)
ldi yh,high(sram_start)
ldi xl,low(ramend-1)
ldi xh,high(ramend-1)
wipe_sram:
st y+,temp
cp yl,xl
cpc yh,xh
brne wipe_sram
;*********************
	ldi 	temp,low(ramend)
	out 	spl,temp
	ldi 	temp,high(ramend)
	out 	sph,temp
;********************* mcu port init
ldi temp,0b11111111
out ddra,temp
ldi temp,0b00000000
out porta,temp

ldi temp,0b11111110
out ddrb,temp
ldi temp,0b00000000
out portb,temp

ldi temp,0b11110010
out ddrd,temp
ldi temp,0b00001101
out portd,temp

ldi temp,0b11111111
out ddrc,temp
ldi temp,0b00000000
out portc,temp 
;********************* mcu init
ldi temp,0b00000000
sts assr,temp
ldi temp,0b00000000
sts tccr2a,temp
ldi temp,0b00000111 ;clk/1024 presc
sts tccr2b,temp
ldi temp,0b00000001
sts timsk2,temp
;ldi temp,tim2_val
;sts tcnt2,temp
;********************vcc rise delay sec
delayms20 5
call dsp_init
delayms20 5
call dsp_clr
call intro
call read_temp
delayms20 25

ldi xh,high(sumee)
ldi xl,low(sumee)
call eeprom_read
sts sum,temp
ldi xh,high(table_dspi)
ldi xl,low(table_dspi)
call eeprom_read
sts dsp_i,temp
call dsp_seti
ldi temp,01
sts _sec,temp
ldi temp,01
sts _min,temp
ldi temp,13
sts _hour,temp
ldi temp,'1'
sts day_bcd,temp
ldi temp,'3'
sts day_bcd+1,temp
ldi temp,'1'
sts month_bcd,temp
ldi temp,'2'
sts month_bcd+1,temp
ldi temp,'8'
sts year_bcd,temp
ldi temp,'0'
sts year_bcd+1,temp

delayms20 25

ldi xh,high(table_p1)
ldi xl,low(table_p1)
call eeprom_read
lds temp2,flag_reg1
cpi temp,'E'
breq p1_en
cpi temp,'D'
breq p1_dis
jmp p1_dis
p1_en:
sbr temp2,0x40
jmp p1_out
p1_dis:
cbr temp2,0x40
p1_out:
sts flag_reg1,temp2
adiw x,1
call eeprom_read
sts p1_cntd,temp
adiw x,1
call eeprom_read
sts p1_spd,temp
ldi yh,high(p1_txt)
ldi yl,low(p1_txt)
ldi xh,high(table_p1txt)
ldi xl,low(table_p1txt)
read_eep1l:
call eeprom_read
adiw x,1
st y+,temp
cpi temp,0xff
brne read_eep1l
st y,temp

ldi xh,high(table_p2)
ldi xl,low(table_p2)
call eeprom_read
lds temp2,flag_reg1
cpi temp,'E'
breq p2_en
cpi temp,'D'
breq p2_dis
jmp p2_dis
p2_en:
sbr temp2,0x20
jmp p2_out
p2_dis:
cbr temp2,0x20
p2_out:
sts flag_reg1,temp2
adiw x,1
call eeprom_read
sts p2_cntd,temp
adiw x,1
call eeprom_read
sts p2_spd,temp
ldi yh,high(p2_txt)
ldi yl,low(p2_txt)
ldi xh,high(table_p2txt)
ldi xl,low(table_p2txt)
read_eep2l:
call eeprom_read
adiw x,1
st y+,temp
cpi temp,0xff
brne read_eep2l
st y,temp

ldi xh,high(table_p3)
ldi xl,low(table_p3)
call eeprom_read
lds temp2,flag_reg1
cpi temp,'E'
breq p3_en
cpi temp,'D'
breq p3_dis
jmp p3_dis
p3_en:
sbr temp2,0x10
jmp p3_out
p3_dis:
cbr temp2,0x10
p3_out:
sts flag_reg1,temp2
adiw x,1
call eeprom_read
sts p3_cntd,temp
adiw x,1
call eeprom_read
sts p3_spd,temp
ldi yh,high(p3_txt)
ldi yl,low(p3_txt)
ldi xh,high(table_p3txt)
ldi xl,low(table_p3txt)
read_eep3l:
call eeprom_read
adiw x,1
st y+,temp
cpi temp,0xff
brne read_eep3l
st y,temp

ldi xh,high(table_p4)
ldi xl,low(table_p4)
call eeprom_read
lds temp2,flag_reg1
cpi temp,'E'
breq p4_en
cpi temp,'D'
breq p4_dis
jmp p4_dis
p4_en:
sbr temp2,0x08
jmp p4_out
p4_dis:
cbr temp2,0x08
p4_out:
sts flag_reg1,temp2
adiw x,1
call eeprom_read
sts p4_cntd,temp
adiw x,1
call eeprom_read
sts p4_spd,temp
ldi yh,high(p4_txt)
ldi yl,low(p4_txt)
ldi xh,high(table_p4txt)
ldi xl,low(table_p4txt)
read_eep4l:
call eeprom_read
adiw x,1
st y+,temp
cpi temp,0xff
brne read_eep4l
st y,temp

ldi xh,high(demo_cntee)
ldi xl,low(demo_cntee)
call eeprom_read
sts demo_cnt,temp
adiw x,1
call eeprom_read
sts demo_cnt+1,temp

ldi xh,high(demo_fee)
ldi xl,low(demo_fee)
call eeprom_read
cpi temp,1
breq demo_on
jmp demo_off
demo_on:
lds temp,flag_reg0
sbr temp,0x80
sts flag_reg0,temp
demo_off:

ldi xh,high(demo_pee)
ldi xl,low(demo_pee)
call eeprom_read
cpi temp,1
breq demo_payed
jmp demo_not_payed
demo_payed:
lds temp,flag_reg1
sbr temp,0x04
sts flag_reg1,temp
demo_not_payed:

ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_read
sts dsp_s8reg,temp
adiw x,1
call eeprom_read
sts dsp_s8regr,temp
adiw x,1
call eeprom_read
sts dsp_t8reg,temp
adiw x,1
call eeprom_read
sts dsp_st16reg0,temp
adiw x,1
call eeprom_read
sts dsp_st16reg1,temp
adiw x,1
call eeprom_read
sts dsp_st16reg2,temp
adiw x,1
call eeprom_read
sts dsp_datereg,temp
adiw x,1
call eeprom_read
sts dsp_tempreg,temp
adiw x,1
call eeprom_read
sts dsp_clkreg,temp
adiw x,1
call eeprom_read
sts dsp_effreg,temp
adiw x,1
call eeprom_read
sts dsp_invreg,temp
call dsp_clr
call load_mem_dsp

ldi temp,0			;set uart 0 GPS
sts ubrr0h,temp
ldi temp,0x81		;set baud rate to 9600 bps
sts ubrr0l,temp
ldi temp,0b10010000
sts ucsr0b,temp
ldi temp,0b00000110
sts ucsr0c,temp

ldi temp,0			;set uart 1 BLUETOOTH
sts ubrr1h,temp
ldi temp,0x0a		;set baud rate to 115200 bps
sts ubrr1l,temp
ldi temp,0b11011000
sts ucsr1b,temp
ldi temp,0b00000110
sts ucsr1c,temp

delayms20 20
;********************
lds temp,flag_reg2
sbr temp,0x02
sts flag_reg2,temp
ldi temp,tim2_val
sts tcnt2,temp
sei
ldi temp,low(blu_buf)
sts blu_bufp,temp
ldi temp,high(blu_buf)
sts blu_bufp+1,temp
lds temp,flag_reg2
sbr temp,0x03				;txc1 buffer ready
sts flag_reg2,temp
;********************
delayms20 25
call temp_load

main:
call gps_rxok
call gps_time_sync
call refresh_screen
call blu_rxok

;call ln24x48_txts
;call ln16x32u_txts
;call ln16x32d_txts

;call ln24x48_txtrs
;call ln16x32u_txtrs
;call ln16x32d_txtrs

call lnu_txts
;call lnm_txts
;call lnd_txts

call lnu_txtrs
;call lnm_txtrs
;call lnd_txtrs

call ln1_txts
call ln2_txts
;call ln3_txts
;call ln4_txts
;call ln5_txts
;call ln6_txts

call ln1_txtrs
call ln2_txtrs
;call ln3_txtrs
;call ln4_txtrs
;call ln5_txtrs
;call ln6_txtrs

call def_prg
call p1_prg
call p2_prg
call p3_prg
call p4_prg

call temp_update
call ln_effect_en

jmp main



/*
  ; Draw horizontal line at Y=8, from X=10 to X=50
  ldi y0, 8       ; Y
  ldi x1, 10      ; X1 
  ldi x2, 50      ; X2
  call draw_hline

  ; Draw vertical line at X=32, from Y=2 to Y=14
  ldi x0, 32      ; X
  ldi y1, 2       ; Y1
  ldi y2, 14      ; Y2
  call draw_vline
  */

  print_wday:
  call clear_display_buffer
  call wday_dsp
  delay 10
  ret

  draw_lines:
  call clear_display_buffer

  ldi x1, 10      ; X1
  ldi y1, 5       ; Y1
  ldi x2, 50      ; X2
  ldi y2, 14      ; Y2
  call draw_line_bresenham

  ldi x1, 2       ; X1
  ldi y1, 5       ; Y1
  ldi x2, 30      ; X2
  ldi y2, 15      ; Y2
  call draw_line_bresenham

  call print_buffer
  delay 3
ret

draw_rects:
  call clear_display_buffer

  ; Draw rect
  ldi y1, 4       ; Y1
  ldi y2, 12	  ; Y2
  ldi x1, 10      ; X1 
  ldi x2, 50      ; X2
  call draw_rect

  ; Draw rect
  ldi y1, 7       ; Y1
  ldi y2, 12	  ; Y2
  ldi x1, 2       ; X1
  ldi x2, 20      ; X2
  call draw_rect

    ; Draw filled rect
  ldi y1, 1       ; Y1
  ldi y2, 6       ; Y2
  ldi x1, 25      ; X1
  ldi x2, 40      ; X2
  call draw_rect_filled

  call print_buffer
  delay 3
ret

  draw_test:
      call clear_display_buffer

      ; Manually draw 5 pixels in a row
      ldi x0, 10
      ldi y0, 8
      call set_pixel

      ldi r16, 11
      ldi r17, 8
      call set_pixel

      ldi r16, 12
      ldi r17, 8
      call set_pixel

      ldi r16, 13
      ldi r17, 8
      call set_pixel

      ldi r16, 14
      ldi r17, 8
      call set_pixel

      call print_buffer
      delay 2
      ret

print_ocircles:
call clear_display_buffer

ldi center_x,8
ldi center_y,8
ldi radius,6 
call draw_circle
call print_buffer
delay 2
ldi center_x,20
ldi center_y,8
ldi radius,7 
call draw_circle
call print_buffer
delay 2
ldi center_x,32
ldi center_y,8
ldi radius,8 
call draw_circle
call print_buffer
delay 2
ldi center_x,44
ldi center_y,8
ldi radius,4 
call draw_circle
call print_buffer

delay 5
ret


  draw_olympic_rings:
      call clear_display_buffer

      ; Top row - 3 circles
      ; Blue ring (left)
      ldi x0, 10      ; Center X
      ldi x1, 6       ; Center Y
      ldi x2, 5       ; Radius
      call draw_circle

      ; Black ring (center)
      ldi x0, 32      ; Center X
      ldi x1, 6       ; Center Y
      ldi x2, 5       ; Radius
      call draw_circle

      ; Red ring (right)
      ldi x0, 54      ; Center X
      ldi x1, 6       ; Center Y
      ldi x2, 5       ; Radius
      call draw_circle

      ; Bottom row - 2 circles (offset)
      ; Yellow ring (left-center)
      ldi x0, 21      ; Center X
      ldi x1, 11      ; Center Y
      ldi x2, 5       ; Radius
      call draw_circle

      ; Green ring (right-center)
      ldi x0, 43      ; Center X
      ldi x1, 11      ; Center Y
      ldi x2, 5       ; Radius
      call draw_circle

      call print_buffer
	  delay 15
      ret

p1_prg:
lds temp,flag_reg1
sbrs temp,p1_int
ret

lds temp,_min
tst temp							;!!!!!!!!!!!!!!!!!!!!!!!!!!
breq p1_mm
ret
p1_mm:
lds temp,_sec
tst temp
breq p1_prg_exe
ret

p1_prg_exe:
;call print_wday
lds temp,ln1_speed
sts mem_save3,temp
lds temp,dsp_st16reg0
sts mem_save4,temp
sbr temp,0x80
sts dsp_st16reg0,temp
call load_p1
lds temp,p1_cntd
sts cnt3,temp
lds temp,flag_reg0
cbr temp,0b01100000
sts flag_reg0,temp
lds temp,flag_reg2
cbr temp,0x20
sts flag_reg2,temp
p1_main:
;-----------------------
call lnu_txts

call gps_rxok
call gps_time_sync
call blu_rxok
call ln_effect_en
;call def_prg		;waits until the program ends, it would stop it
;-----------------------
lds temp,flag_reg2
sbrc temp,x_int
jmp p1_prg_eot
lds temp,flag_reg0
sbrs temp,min_f
jmp p1_main
cbr temp,0x20
sts flag_reg0,temp
lds temp,cnt3
dec temp
sts cnt3,temp
tst temp
breq p1_prg_eot
jmp p1_main
p1_prg_eot:
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_read
sts dsp_st16reg0,temp
lds temp,mem_save3
sts ln1_speed,temp
call dsp_clr
call load_mem_dsp
ret

load_p1:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zh,high(p1_txt)
ldi zl,low(p1_txt)
load_p1loop:
ld temp,z+
st y+,temp
cpi temp,0xff
brne load_p1loop
st y,temp
lds temp,p1_spd
sts ln1_speed,temp
call lnu_txt_init
ret

p2_prg:
lds temp,flag_reg1
sbrs temp,p2_int
ret

lds temp,_min
cpi temp,15
breq p2_mm
ret
p2_mm:
lds temp,_sec
tst temp
breq p2_prg_exe
ret

p2_prg_exe:
;call print_wday
lds temp,ln1_speed
sts mem_save3,temp
lds temp,dsp_st16reg0
sts mem_save4,temp
sbr temp,0x80
sts dsp_st16reg0,temp
call load_p2
lds temp,p2_cntd
sts cnt3,temp
lds temp,flag_reg0
cbr temp,0b01100000
sts flag_reg0,temp
lds temp,flag_reg2
cbr temp,0x20
sts flag_reg2,temp
p2_main:
;-----------------------
call lnu_txts

call gps_rxok
call gps_time_sync
call blu_rxok
call ln_effect_en
;call def_prg		;waits until the program ends, it would stop it
;-----------------------
lds temp,flag_reg2
sbrc temp,x_int
jmp p2_prg_eot
lds temp,flag_reg0
sbrs temp,min_f
jmp p2_main
cbr temp,0x20
sts flag_reg0,temp
lds temp,cnt3
dec temp
sts cnt3,temp
tst temp
breq p2_prg_eot
jmp p2_main
p2_prg_eot:
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_read
sts dsp_st16reg0,temp
lds temp,mem_save3
sts ln1_speed,temp
call dsp_clr
call load_mem_dsp
ret

load_p2:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zh,high(p2_txt)
ldi zl,low(p2_txt)
load_p2loop:
ld temp,z+
st y+,temp
cpi temp,0xff
brne load_p2loop
st y,temp
lds temp,p2_spd
sts ln1_speed,temp
call lnu_txt_init
ret

p3_prg:
lds temp,flag_reg1
sbrs temp,p3_int
ret

lds temp,_min
cpi temp,30
breq p3_mm
ret
p3_mm:
lds temp,_sec
tst temp
breq p3_prg_exe
ret

p3_prg_exe:
;call print_wday
lds temp,ln1_speed
sts mem_save3,temp
lds temp,dsp_st16reg0
sts mem_save4,temp
sbr temp,0x80
sts dsp_st16reg0,temp
call load_p3
lds temp,p3_cntd
sts cnt3,temp
lds temp,flag_reg0
cbr temp,0b01100000
sts flag_reg0,temp
lds temp,flag_reg2
cbr temp,0x20
sts flag_reg2,temp
p3_main:
;-----------------------
call lnu_txts

call gps_rxok
call gps_time_sync
call blu_rxok
call ln_effect_en
;call def_prg		;waits until the program ends, it would stop it
;-----------------------
lds temp,flag_reg2
sbrc temp,x_int
jmp p3_prg_eot
lds temp,flag_reg0
sbrs temp,min_f
jmp p3_main
cbr temp,0x20
sts flag_reg0,temp
lds temp,cnt3
dec temp
sts cnt3,temp
tst temp
breq p3_prg_eot
jmp p3_main
p3_prg_eot:
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_read
sts dsp_st16reg0,temp
lds temp,mem_save3
sts ln1_speed,temp
call dsp_clr
call load_mem_dsp
ret

load_p3:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zh,high(p3_txt)
ldi zl,low(p3_txt)
load_p3loop:
ld temp,z+
st y+,temp
cpi temp,0xff
brne load_p3loop
st y,temp
lds temp,p3_spd
sts ln1_speed,temp
call lnu_txt_init
ret

p4_prg:
lds temp,flag_reg1
sbrs temp,p4_int
ret

lds temp,_min
cpi temp,45
breq p4_mm
ret
p4_mm:
lds temp,_sec
tst temp
breq p4_prg_exe
ret

p4_prg_exe:
;call print_wday
lds temp,ln1_speed
sts mem_save3,temp
lds temp,dsp_st16reg0
sts mem_save4,temp
sbr temp,0x80
sts dsp_st16reg0,temp
call load_p4
lds temp,p4_cntd
sts cnt3,temp
lds temp,flag_reg0
cbr temp,0b01100000
sts flag_reg0,temp
lds temp,flag_reg2
cbr temp,0x20
sts flag_reg2,temp
p4_main:
;-----------------------
call lnu_txts

call gps_rxok
call gps_time_sync
call blu_rxok
call ln_effect_en
;call def_prg		;waits until the program ends, it would stop it
;-----------------------
lds temp,flag_reg2
sbrc temp,x_int
jmp p4_prg_eot
lds temp,flag_reg0
sbrs temp,min_f
jmp p4_main
cbr temp,0x20
sts flag_reg0,temp
lds temp,cnt3
dec temp
sts cnt3,temp
tst temp
breq p4_prg_eot
jmp p4_main
p4_prg_eot:
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_read
sts dsp_st16reg0,temp
lds temp,mem_save3
sts ln1_speed,temp
call dsp_clr
call load_mem_dsp
ret

load_p4:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zh,high(p4_txt)
ldi zl,low(p4_txt)
load_p4loop:
ld temp,z+
st y+,temp
cpi temp,0xff
brne load_p4loop
st y,temp
lds temp,p4_spd
sts ln1_speed,temp
call lnu_txt_init
ret
;----------------------------------def_prg: 1/m
def_prg:
lds temp,flag_reg0
sbrs temp,min_p
ret
cbr temp,0x40
sts flag_reg0,temp

lds temp,flag_reg1
sbrs temp,demo_p
call demo_exe

lds temp,prg00_cnt
inc temp
sts prg00_cnt,temp
cpi temp,15
breq prg00_exe
ret
prg00_exe:
clr temp
sts prg00_cnt,temp

lds temp,ln1_speed
sts mem_save1,temp
lds temp,dsp_st16reg0
sts mem_save2,temp

lds temp,flag_reg0
sbrc temp,demo_f
call load_lnu_prg0

lds temp,flag_reg1
sbrc temp,lma_int
call load_lnu_prg4

lds temp,flag_reg1
sbrc temp,cra_int
call load_lnu_prg5

lds temp,mem_save2
sts dsp_st16reg0,temp 
lds temp,mem_save1
sts ln1_speed,temp
call dsp_clr
call load_mem_dsp
lds temp,flag_reg2
sbr temp,0x20
sts flag_reg2,temp
ret

demo_exe:
lds temp,flag_reg0
sbrc temp,demo_f
ret
lds temp,demo_cntm
inc temp
sts demo_cntm,temp
cpi temp,2						;1h
breq demo_incm
ret

demo_incm:
clr temp
sts demo_cntm,temp
lds yh,demo_cnt
lds yl,demo_cnt+1
adiw y,1
sts demo_cnt,yh
sts demo_cnt+1,yl
ldi temp,low(744)				;744h = 31days
ldi temp2,high(744)
cp temp,yl
cpc temp2,yh									
breq demo_act
mov temp,yh
ldi xh,high(demo_cntee)
ldi xl,low(demo_cntee)
call eeprom_write
mov temp,yl
adiw x,1
call eeprom_write
ret
demo_act:
lds temp,flag_reg0
sbr temp,0x80
sts flag_reg0,temp
ldi temp,1
ldi xh,high(demo_fee)
ldi xl,low(demo_fee)
call eeprom_write
ret

prg00_pre_main:
lds temp,dsp_st16reg0
sbr temp,0x80
sts dsp_st16reg0,temp
lds temp,flag_reg0
cbr temp,0x40
sts flag_reg0,temp
prg00_main:
;-----------------------
call lnu_txts
call gps_rxok
call gps_time_sync
;call blu_rxok
;-----------------------
lds temp,flag_reg0
sbrs temp,min_p
jmp prg00_main
cbr temp,0x40
sts flag_reg0,temp
ret

load_lnu_prg0:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zl,byte3(table_ln1txt_prg0*2)
out RAMPZ,ZL
ldi zh,high(table_ln1txt_prg0*2)
ldi zl,low(table_ln1txt_prg0*2)
read_flash_lnuprg0:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne read_flash_lnuprg0
st y,temp
ldi temp,18
sts ln1_speed,temp
call lnu_txt_init
jmp prg00_pre_main

load_lnu_prg4:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zl,byte3(table_ln1txt_lma*2)
out RAMPZ,ZL
ldi zh,high(table_ln1txt_lma*2)
ldi zl,low(table_ln1txt_lma*2)
read_flash_lnulma:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne read_flash_lnulma
st y,temp
ldi temp,24
sts ln1_speed,temp
call lnu_txt_init
jmp prg00_pre_main

load_lnu_prg5:
ldi yh,high(ln1_textch)
ldi yl,low(ln1_textch)
ldi zl,byte3(table_ln1txt_cra*2)
out RAMPZ,ZL
ldi zh,high(table_ln1txt_cra*2)
ldi zl,low(table_ln1txt_cra*2)
read_flash_lnucra:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne read_flash_lnucra
st y,temp
ldi temp,24
sts ln1_speed,temp
call lnu_txt_init
jmp prg00_pre_main

load_mem_dsp:
lds temp,dsp_st16reg0
sbrc temp,lnu_sena
call load_lnu
lds temp,dsp_st16reg0
sbrc temp,lnm_sena
call load_lnm
lds temp,dsp_st16reg0
sbrc temp,lnd_sena
call load_lnd

lds temp,dsp_st16reg1
sbrc temp,lnu_rsena
call load_lnur
lds temp,dsp_st16reg1
sbrc temp,lnm_rsena
call load_lnmr
lds temp,dsp_st16reg1
sbrc temp,lnd_rsena
call load_lndr

lds temp,dsp_st16reg2
sbrc temp,lng_sena
call load_ln24x48
lds temp,dsp_st16reg2
sbrc temp,lng_rsena
call load_ln24x48r

lds temp,dsp_st16reg0
sbrc temp,lnbu_sena
call load_ln16x32u
lds temp,dsp_st16reg0
sbrc temp,lnbd_sena
call load_ln16x32d

lds temp,dsp_st16reg1
sbrc temp,lnbu_rsena
call load_ln16x32ur
lds temp,dsp_st16reg1
sbrc temp,lnbd_rsena
call load_ln16x32dr

lds temp,dsp_s8reg
sbrc temp,ln1_sena
call load_ln1
lds temp,dsp_s8reg
sbrc temp,ln2_sena
call load_ln2
lds temp,dsp_s8reg
sbrc temp,ln3_sena
call load_ln3
lds temp,dsp_s8reg
sbrc temp,ln4_sena
call load_ln4
lds temp,dsp_s8reg
sbrc temp,ln5_sena
call load_ln5
lds temp,dsp_s8reg
sbrc temp,ln6_sena
call load_ln6

lds temp,dsp_s8regr
sbrc temp,ln1_rsena
call load_ln1r
lds temp,dsp_s8regr
sbrc temp,ln2_rsena
call load_ln2r
lds temp,dsp_s8regr
sbrc temp,ln3_rsena
call load_ln3r
lds temp,dsp_s8regr
sbrc temp,ln4_rsena
call load_ln4r
lds temp,dsp_s8regr
sbrc temp,ln5_rsena
call load_ln5r
lds temp,dsp_s8regr
sbrc temp,ln6_rsena
call load_ln6r

call ln1_txt_dsp
call ln2_txt_dsp
;call ln3_txt_dsp
;call ln4_txt_dsp
;call ln5_txt_dsp
;call ln6_txt_dsp
call lnu_txt_dsp
;call lnm_txt_dsp
;call lnd_txt_dsp
;call lnbu_txt_dsp
;call lnbd_txt_dsp
ret

ln_effect_en:
lds temp,dsp_effreg
sbrc temp,ln1_eff
call ln_effect
lds temp,dsp_effreg
sbrc temp,ln2_eff
call ln_effect
/*
lds temp,dsp_effreg
sbrc temp,ln3_eff
call ln_effect
lds temp,dsp_effreg
sbrc temp,ln4_eff
call ln_effect
lds temp,dsp_effreg
sbrc temp,ln5_eff
call ln_effect
lds temp,dsp_effreg
sbrc temp,ln6_eff
call ln_effect
*/
ret

ln_effect:
lds temp,flag_reg0
sbrs temp,ln_efspeed
ret
cbr temp,0x08
sts flag_reg0,temp

lds temp,flag_reg0
sbrs temp,ln_eff
call inc_lnef
lds temp,flag_reg0
sbrc temp,ln_eff
call dec_lnef

lds temp,lnef_cnt
cpi temp,14
breq set_eff
cpi temp,1
breq clr_eff
ret
clr_eff:
lds temp,flag_reg0
cbr temp,0x10
sts flag_reg0,temp
ret
set_eff:
lds temp,flag_reg0
sbr temp,0x10
sts flag_reg0,temp
ret

inc_lnef:
lds temp,lnef_cnt
inc temp
sts lnef_cnt,temp
sts dsp_i,temp
call dsp_seti_ln
ret
dec_lnef:
lds temp,lnef_cnt
dec temp
sts lnef_cnt,temp
sts dsp_i,temp
call dsp_seti_ln
ret


logo_print:
lds temp,dsp_invreg
cbr temp,0x01
sts dsp_invreg,temp
call print128x48p
ret
logo_printi:
lds temp,dsp_invreg
sbr temp,0x01
sts dsp_invreg,temp
call print128x48p
ret
print128x48p:
sbi portb,led_
ldi zl,byte3(table_US_128x48*2)
out RAMPZ,ZL
ldi zh,high(table_US_128x48*2)
ldi zl,low(table_US_128x48*2)
lds temp4,dsp_invreg
ldi temp,1
ln1_ploop128x48:
sts max7291_adr,temp
clr temp3
l1:
elpm temp2,z+
sbrc temp4,logo_i
com temp2
sts max7291_data,temp2
call send_16b
inc temp3
cpi temp3,16
brne l1
call ln1_en
inc temp
cpi temp,9
brne ln1_ploop128x48
ldi temp,1
ln2_ploop128x48:
sts max7291_adr,temp
clr temp3
l2:
elpm temp2,z+
sbrc temp4,logo_i
com temp2
sts max7291_data,temp2
call send_16b
inc temp3
cpi temp3,16
brne l2
call ln2_en
inc temp
cpi temp,9
brne ln2_ploop128x48
ldi temp,1
ln3_ploop128x48:
sts max7291_adr,temp
clr temp3
l3:
elpm temp2,z+
sbrc temp4,logo_i
com temp2
sts max7291_data,temp2
call send_16b
inc temp3
cpi temp3,16
brne l3
call ln3_en
inc temp
cpi temp,9
brne ln3_ploop128x48
ldi temp,1
ln4_ploop128x48:
sts max7291_adr,temp
clr temp3
l4:
elpm temp2,z+
sbrc temp4,logo_i
com temp2
sts max7291_data,temp2
call send_16b
inc temp3
cpi temp3,16
brne l4
call ln4_en
inc temp
cpi temp,9
brne ln4_ploop128x48
ldi temp,1
ln5_ploop128x48:
sts max7291_adr,temp
clr temp3
l5:
elpm temp2,z+
sbrc temp4,logo_i
com temp2
sts max7291_data,temp2
call send_16b
inc temp3
cpi temp3,16
brne l5
call ln5_en
inc temp
cpi temp,9
brne ln5_ploop128x48
ldi temp,1
ln6_ploop128x48:
sts max7291_adr,temp
clr temp3
l6:
elpm temp2,z+
sbrc temp4,logo_i
com temp2
sts max7291_data,temp2
call send_16b
inc temp3
cpi temp3,16
brne l6
call ln6_en
inc temp
cpi temp,9
brne ln6_ploop128x48
ret


ln24x48_txts:
lds temp,dsp_st16reg2
sbrs temp,lng_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call ln24x48_txtl
ret
ln24x48_txtrs:
lds temp,dsp_st16reg2
sbrs temp,lng_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call ln24x48_txtr
ret

ln16x32u_txts:
lds temp,dsp_st16reg0
sbrs temp,lnbu_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call ln16x32u_txtl
ret
ln16x32u_txtrs:
lds temp,dsp_st16reg1
sbrs temp,lnbu_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call ln16x32u_txtr
ret

ln16x32d_txts:
lds temp,dsp_st16reg0
sbrs temp,lnbd_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln3_speedf
ret
cbr temp,0x20
sts dsp_speedreg,temp
sbi portb,led_
call ln16x32d_txtl
ret
ln16x32d_txtrs:
lds temp,dsp_st16reg1
sbrs temp,lnbd_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln3_speedf
ret
cbr temp,0x20
sts dsp_speedreg,temp
sbi portb,led_
call ln16x32d_txtr
ret

lnu_txts:
lds temp,dsp_st16reg0
sbrs temp,lnu_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call lnu_txtl
ret
lnu_txtrs:
lds temp,dsp_st16reg1
sbrs temp,lnu_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call lnu_txtr
ret

lnm_txts:
lds temp,dsp_st16reg0
sbrs temp,lnm_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln3_speedf
ret
cbr temp,0x20
sts dsp_speedreg,temp
sbi portb,led_
call lnm_txtl
ret
lnm_txtrs:
lds temp,dsp_st16reg1
sbrs temp,lnm_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln3_speedf
ret
cbr temp,0x20
sts dsp_speedreg,temp
sbi portb,led_
call lnm_txtr
ret

lnd_txts:
lds temp,dsp_st16reg0
sbrs temp,lnd_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln5_speedf
ret
cbr temp,0x08
sts dsp_speedreg,temp
sbi portb,led_
call lnd_txtl
ret
lnd_txtrs:
lds temp,dsp_st16reg1
sbrs temp,lnd_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln5_speedf
ret
cbr temp,0x08
sts dsp_speedreg,temp
sbi portb,led_
call lnd_txtr
ret

;-----------------------------serv_prg: 1/s
serv_prg:
;call sumt_check
;call wint_check
call dst_check
call lma_txt15
call cra_txt15
ret
;-----------------------------wdog_reset:
/*
lds temp,_hour
cpi temp,1
breq res1
ret
res1:
lds temp,_min
cpi temp,59
breq res11
ret
res11:
lds temp,_sec
tst temp
breq res_exe
ret
res_exe:
call wdt_on
rst_loop0:
nop
nop
jmp rst_loop0
*/

lma_txt15:
lds temp,flag_reg1
cbr temp,0x02
sts flag_reg1,temp
lds temp,month
cpi temp,12
breq lma1
ret
lma1:
lds temp,day
cpi temp,31
breq lma_exe
ret
lma_exe:
lds temp,flag_reg1
sbr temp,0x02
sts flag_reg1,temp
ret

cra_txt15:
lds temp,flag_reg1
cbr temp,0x01
sts flag_reg1,temp
lds temp,month
cpi temp,12
breq cra1
ret
cra1:
lds temp,day
cpi temp,23
breq cra_exe
ret
cra_exe:
lds temp,flag_reg1
sbr temp,0x01
sts flag_reg1,temp
ret

sumt_check:
lds temp,flag_reg4
sbr temp,0x80
cbr temp,0x40		;clear wint_done, ready for the next change
sts flag_reg4,temp
sumt_exe:
ldi xl,low(sumee)
ldi xh,high(sumee)
ldi temp,1
sts sum,temp
call eeprom_write
ret

wint_check:
lds temp,flag_reg4
sbr temp,0x40
cbr temp,0x80		;clear sumt_done, ready for the next change
sts flag_reg4,temp
wint_exe:
ldi xl,low(sumee)
ldi xh,high(sumee)
ldi temp,0
sts sum,temp
call eeprom_write
ret

;==============================================================================
; Calculate Day of Week from Date (Sakamoto's Algorithm)
; Input: day, month, year (from GPS)
; Output: wday (0=Sunday, 1=Monday ... 6=Saturday)
; Uses: temp, temp2, temp3, templ, temph, temp4, temp5, temp6
;==============================================================================

calc_day_of_week:
       ; Load date values
       lds temp, year       ; year (0-99)
       lds temp2, month     ; month (1-12)
       lds temp3, day       ; day (1-31)

       ; Store year offset
       mov temp4, temp      ; r20 = year

       ; Adjust for January and February (treat as month 13,14 of previous year)
       cpi temp2, 3         ; if month >= 3
       brsh dow_month_ok

       ; Month is 1 or 2, adjust
       subi temp2, -12      ; month += 12 (Jan=13, Feb=14)

       ; Safely decrement year (handle year 00 -> 99)
       tst temp4
       brne dow_dec_yr
       ldi temp4, 100       ; Load 100 so dec makes it 99
   dow_dec_yr:
       dec temp4            ; year -= 1

   dow_month_ok:
       ; Get month offset from table
       ldi zh, high(month_offset_table*2)
       ldi zl, low(month_offset_table*2)
       mov temp, temp2
       subi temp, 3         ; Convert month to 0-11 index (Mar=0, Apr=1...)
       clr temp5
       add zl, temp
       adc zh, temp5
       lpm temp6, z         ; Get offset from table

       ; Calculate: day + month_offset + year + year/4
       mov templ, temp3     ; Start with day
       add templ, temp6     ; Add month offset
       add templ, temp4     ; Add year

       mov temp, temp4
       lsr temp
       lsr temp             ; year/4
       add templ, temp

       ; No extra century offset needed for 2000-2099 with this table!

   dow_mod7:
       cpi templ, 7
       brlo dow_done
       subi templ, 7
       rjmp dow_mod7

   dow_done:
       ; Result: 0=Sunday, 1=Monday ... 6=Saturday
       sts wday, templ
ret

;==============================================================================
; Check for DST - Last Sunday of March/October at 3:00 AM
; Automatically calculates day-of-week from GPS date
;==============================================================================
dst_check:
; First calculate day of week from GPS date
call calc_day_of_week

lds temp,month
cpi temp,3              ; March?
breq check_march_dst
cpi temp,10             ; October?
breq check_oct_dst
ret

check_march_dst:
; Last Sunday of March (Summer Time - Spring Forward)
; March has 31 days, last Sunday is between 25-31
lds temp,day
cpi temp,25             ; Must be day 25 or later
brlo dst_exit

lds temp,wday           ; Get calculated day of week
cpi temp,0              ; Sunday = 0
brne dst_exit

; It's a Sunday in last week of March
; Check hour = 3 AM (per EU DST rules) 01:00 UTC (03:00 EET / 04:00 EEST)
lds temp,_hour
cpi temp,3
brne dst_exit
lds temp,_min
cpi temp,0
brne dst_exit

; Trigger summer DST
lds temp,flag_reg4
sbrc temp,sumt_done     ; Already done?
ret

jmp sumt_check        ; Jump to existing summer time code

check_oct_dst:
; Last Sunday of October (Winter Time - Fall Back)
; October has 31 days, last Sunday is between 25-31
lds temp,day
cpi temp,25
brlo dst_exit

lds temp,wday
cpi temp,0
brne dst_exit

; It's a Sunday in last week of October
; Check hour = 4 AM
lds temp,_hour
cpi temp,4
brne dst_exit
lds temp,_min
cpi temp,0
brne dst_exit

; Trigger winter DST
lds temp,flag_reg4
sbrc temp,wint_done     ; Already done?
ret

jmp wint_check        ; Jump to existing winter time code

dst_exit:
ret

temp_update:
lds temp,flag_reg0
sbrs temp,refresh_temp
ret
cbr temp,0x04
sts flag_reg0,temp
sbi portb,led_
call read_temp
call temp_load
ret

refresh_screen:
lds temp,flag_reg0
sbrs temp,refresh_scr
ret
cbr temp,0x01
sts flag_reg0,temp
sbi portb,led_
clr fbin1
clr fbin2
lds fbin0,_hour
call bin3bcd
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
sts hour_bcd,temp
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
sts hour_bcd+1,temp
clr fbin1
clr fbin2
lds fbin0,_min
call bin3bcd
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
sts min_bcd,temp
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
sts min_bcd+1,temp
clr fbin1
clr fbin2
lds fbin0,_sec
call bin3bcd
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
sts sec_bcd,temp
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
sts sec_bcd+1,temp
;--------------------------
lds temp,dsp_clkreg
sbrc temp,ln1_c
call o1_disp
lds temp,dsp_clkreg
sbrc temp,ln2_c
call o2_disp
lds temp,dsp_clkreg
sbrc temp,ln3_c
call o3_disp
lds temp,dsp_clkreg
sbrc temp,ln4_c
call o4_disp
lds temp,dsp_clkreg
sbrc temp,ln5_c
call o5_disp
lds temp,dsp_clkreg
sbrc temp,ln6_c
call o6_disp
;--------------------------
lds temp,dsp_tempreg
sbrc temp,ln1_t
call s1_disp
lds temp,dsp_tempreg
sbrc temp,ln2_t
call s2_disp
lds temp,dsp_tempreg
sbrc temp,ln3_t
call s3_disp
lds temp,dsp_tempreg
sbrc temp,ln4_t
call s4_disp
lds temp,dsp_tempreg
sbrc temp,ln5_t
call s5_disp
lds temp,dsp_tempreg
sbrc temp,ln6_t
call s6_disp
;-----------------------------
lds temp,dsp_datereg
sbrc temp,ln1_d
call d1_disp
lds temp,dsp_datereg
sbrc temp,ln2_d
call d2_disp
lds temp,dsp_datereg
sbrc temp,ln3_d
call d3_disp
lds temp,dsp_datereg
sbrc temp,ln4_d
call d4_disp
lds temp,dsp_datereg
sbrc temp,ln5_d
call d5_disp
lds temp,dsp_datereg
sbrc temp,ln6_d
call d6_disp
ret

;----------------------------gps-time_sync:
gps_time_sync:
lds temp,flag_reg0
sbrs temp,sec_f
ret
cbr temp,0x02
sts flag_reg0,temp

call serv_prg
;call gps_exe

lds temp,_sec
cpi temp,30
breq get_gps_time
ret
get_gps_time:
lds temp,gps_char
cpi temp,'A'
breq gps_time_valid
ret
gps_time_valid:
sbi portb,led_
lds temp,temp_sec
sts _sec,temp
lds temp,temp_min
sts _min,temp
lds temp,temp_hour
sts _hour,temp
lds temp,temp_day
sts day_bcd,temp
lds temp,temp_day+1
sts day_bcd+1,temp
lds temp,temp_month
sts month_bcd,temp
lds temp,temp_month+1
sts month_bcd+1,temp
lds temp,temp_year
sts year_bcd,temp
lds temp,temp_year+1
sts year_bcd+1,temp
lds temp,month_bcd
andi temp,0x0f
swap temp
lds temp2,month_bcd+1
andi temp2,0x0f
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
sts month,temp
lds temp,day_bcd
andi temp,0x0f
swap temp
lds temp2,day_bcd+1
andi temp2,0x0f
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
sts day,temp
lds temp,year_bcd
andi temp,0x0f
swap temp
lds temp2,year_bcd+1
andi temp2,0x0f
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
sts year,temp
ret
;-----------------------------
gps_exe:
lds temp,_sec
cpi temp,28
breq gps_ena
cpi temp,31
breq gps_dis
ret
gps_ena:
ldi temp,0b10010000
;ldi temp,0b00000000
sts ucsr0b,temp
ret
gps_dis:
;ldi temp,0b10010000
ldi temp,0b00000000
sts ucsr0b,temp
ret

ln1_txts:
lds temp,dsp_s8reg
sbrs temp,ln1_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call ln1_txtl
ret
ln1_txtrs:
lds temp,dsp_s8regr
sbrs temp,ln1_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln1_speedf
ret
cbr temp,0x80
sts dsp_speedreg,temp
sbi portb,led_
call ln1_txtr
ret
ln2_txts:
lds temp,dsp_s8reg
sbrs temp,ln2_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln2_speedf
ret
cbr temp,0x40
sts dsp_speedreg,temp
sbi portb,led_
call ln2_txtl
ret
ln2_txtrs:
lds temp,dsp_s8regr
sbrs temp,ln2_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln2_speedf
ret
cbr temp,0x40
sts dsp_speedreg,temp
sbi portb,led_
call ln2_txtr
ret
ln3_txts:
lds temp,dsp_s8reg
sbrs temp,ln3_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln3_speedf
ret
cbr temp,0x20
sts dsp_speedreg,temp
sbi portb,led_
call ln3_txtl
ret
ln3_txtrs:
lds temp,dsp_s8regr
sbrs temp,ln3_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln3_speedf
ret
cbr temp,0x20
sts dsp_speedreg,temp
sbi portb,led_
call ln3_txtr
ret
ln4_txts:
lds temp,dsp_s8reg
sbrs temp,ln4_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln4_speedf
ret
cbr temp,0x10
sts dsp_speedreg,temp
sbi portb,led_
call ln4_txtl
ret
ln4_txtrs:
lds temp,dsp_s8regr
sbrs temp,ln4_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln4_speedf
ret
cbr temp,0x10
sts dsp_speedreg,temp
sbi portb,led_
call ln4_txtr
ret
ln5_txts:
lds temp,dsp_s8reg
sbrs temp,ln5_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln5_speedf
ret
cbr temp,0x08
sts dsp_speedreg,temp
sbi portb,led_
call ln5_txtl
ret
ln5_txtrs:
lds temp,dsp_s8regr
sbrs temp,ln5_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln5_speedf
ret
cbr temp,0x08
sts dsp_speedreg,temp
sbi portb,led_
call ln5_txtr
ret
ln6_txts:
lds temp,dsp_s8reg
sbrs temp,ln6_sena
ret
lds temp,dsp_speedreg
sbrs temp,ln6_speedf
ret
cbr temp,0x04
sts dsp_speedreg,temp
sbi portb,led_
call ln6_txtl
ret
ln6_txtrs:
lds temp,dsp_s8regr
sbrs temp,ln6_rsena
ret
lds temp,dsp_speedreg
sbrs temp,ln6_speedf
ret
cbr temp,0x04
sts dsp_speedreg,temp
sbi portb,led_
call ln6_txtr
ret

gps_rxok:
lds temp,flag_reg2
sbrs temp,gps_rx
ret
cbr temp,0x40
sts flag_reg2,temp
sbi portb,led_
ldi zl,low(gps_buf+1)
ldi zh,high(gps_buf+1)
ld temp,z+
cpi temp,'G'
brne no_string_gps
ld temp,z+
cpi temp,'P'
brne no_string_gps
ld temp,z+
cpi temp,'R'
brne no_string_gps
ld temp,z+
cpi temp,'M'
brne no_string_gps
ld temp,z+
cpi temp,'C'
brne no_string_gps
jmp string_gps
no_string_gps:
ret
string_gps:
ldi zl,low(gps_buf+7)
ldi zh,high(gps_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
ld temp2,z
andi temp2,0x0f
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
inc tbin0
inc tbin0
lds temp2,sum
cpi temp2,1
breq sum_tim
jmp win_tim
sum_tim:
inc tbin0
win_tim:
mov temp,tbin0
cpi temp,24
brne noth_2x
clr temp
noth_2x:
cpi temp,25
brne noth_2y
ldi temp,1
noth_2y:
cpi temp,26
brne noth_3y
ldi temp,2
noth_3y:
sts temp_hour,temp		;gps hour
ldi zl,low(gps_buf+9)
ldi zh,high(gps_buf+9)
ld temp,z+
andi temp,0x0f
swap temp
ld temp2,z
andi temp2,0x0f
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
sts temp_min,tbin0		;gps minute
ldi zl,low(gps_buf+11)
ldi zh,high(gps_buf+11)
ld temp,z+
andi temp,0x0f
swap temp
ld temp2,z
andi temp2,0x0f
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
sts temp_sec,tbin0		;gps second
ldi zl,low(gps_buf+17)
ldi zh,high(gps_buf+17)
ld temp,z
sts gps_char,temp		;gps char
ldi zl,low(gps_buf)
ldi zh,high(gps_buf)
CLR TEMP2
date_loop:
ld temp,z+
cpi temp,','
BREQ MSGP
RJMP DATE_LOOP
MSGP:
INC TEMP2
CPI TEMP2,9
breq got_date
jmp date_loop
got_date:
ld temp,z+
sts temp_day,temp		;gps day
ld temp,z+
sts temp_day+1,temp		;gps day
ld temp,z+
sts temp_month,temp		;gps month
ld temp,z+
sts temp_month+1,temp	;gps month
ld temp,z+
sts temp_year,temp		;gps year
ld temp,z
sts temp_year+1,temp	;gps year
ret

blu_rxerr:
cbr temp,0x80
sts flag_reg1,temp
call send_err200bl
delayms20 20
ret

blu_rxok:
lds temp,flag_reg1
sbrc temp,bluerr_int
jmp blu_rxerr
lds temp,flag_reg2
sbrs temp,blu_rx
ret
cbr temp,0x08
sts flag_reg2,temp
sbi portb,led_
ldi zl,low(blu_buf)
ldi zh,high(blu_buf)
ld temp,z+
cpi temp,'t'
breq soft_test
cpi temp,'r'
breq soft_reset
cpi temp,'x'
breq clr_all
cpi temp,'i'
breq intensity
cpi temp,'?'
breq version
cpi temp,'s'
breq set_sum
cpi temp,'w'
breq set_wint
cpi temp,'p'
breq pasword
cpi temp,'y'
breq send_i
cpi temp,'q'
breq set_clk
cpi temp,'l'
brne no_string
ld temp,z
cpi temp,'n'
brne no_string
jmp string
no_string:
jmp no_string_exe
version:
jmp version_exe
intensity:
jmp intensity_exe
clr_all:
jmp clr_all_exe
soft_test:
jmp soft_test_exe
set_sum:
jmp sum_exec
set_wint:
jmp wint_exec
soft_reset:
jmp soft_reset_exe
send_i:
jmp send_intensity
set_clk:
jmp set_clock

pasword:
ld temp,z+
cpi temp,'-'
brne no_rew
jmp demo_rew
no_rew:
cpi temp,'1'
brne no_p1
jmp p1_exe
no_p1:
cpi temp,'2'
brne no_p2
jmp p2_exe
no_p2:
cpi temp,'3'
brne no_p3
jmp p3_exe
no_p3:
cpi temp,'4'
brne no_p4
jmp p4_exe
no_p4:
cpi temp,'c'
brne no_pc
jmp pc_exe
no_pc:
cpi temp,'s'
breq pasws
jmp no_string_exe
pasws:
ld temp,z+
cpi temp,'w'
breq pasww
jmp no_string_exe
pasww:
ld temp,z+
cpi temp,PSW_1
breq psw1
jmp invalid_psw
psw1:
ld temp,z+
cpi temp,PSW_2
breq psw2
jmp invalid_psw
psw2:
ld temp,z+
cpi temp,PSW_3
breq psw3
jmp invalid_psw
psw3:
ld temp,z
cpi temp,PSW_4
breq psw4
jmp invalid_psw
psw4:
call send_thnxbl
lds temp,flag_reg1
sbr temp,0x04
sts flag_reg1,temp
lds temp,flag_reg0
cbr temp,0x80
sts flag_reg0,temp
clr temp
ldi xh,high(demo_fee)
ldi xl,low(demo_fee)
call eeprom_write
ldi temp,1
ldi xh,high(demo_pee)
ldi xl,low(demo_pee)
call eeprom_write
ret
invalid_psw:
call send_pswbl
ret
demo_rew:
call send_okbl
lds temp,flag_reg1
cbr temp,0x04
sts flag_reg1,temp
lds temp,flag_reg0
cbr temp,0x80
sts flag_reg0,temp
clr temp
ldi xh,high(demo_fee)
ldi xl,low(demo_fee)
call eeprom_write
clr temp
ldi xh,high(demo_pee)
ldi xl,low(demo_pee)
call eeprom_write
;clr temp
ldi temp,0x02
ldi xh,high(demo_cntee)
ldi xl,low(demo_cntee)
call eeprom_write
adiw x,1
ldi temp,0xe6
call eeprom_write
ret
soft_reset_exe:
call send_okbl
call send_reset
delayms20 25
jmp res_wait
; after Display Info and Display Test: show the saved mode again
; a running program ends, because its text buffer gets reloaded
dsp_restore:
call mode_chg
call dsp_clr
call load_mem_dsp
ret
soft_test_exe:     ;***********************************************
call send_okbl
call print_wday
call draw_lines
call draw_rects
call draw_olympic_rings
call dsp_sftest
delay 15
call dsp_restore
ret
sum_exec:
ldi xl,low(sumee)
ldi xh,high(sumee)
ldi temp,1
sts sum,temp
call eeprom_write
call send_okbl
ret
wint_exec:
ldi xl,low(sumee)
ldi xh,high(sumee)
ldi temp,0
sts sum,temp
call eeprom_write
call send_okbl
ret
clr_all_exe:
lds temp,flag_reg2
sbr temp,0x20
sts flag_reg2,temp
call send_okbl
call dsp_clr
ret
intensity_exe:
call set_iall
ret
version_exe:
call send_version
delay 10
call dsp_restore
ret
no_string_exe:
call send_erbl
ret
send_intensity:
delayms20 25
call txc1_busy
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
ldi temp,'i'
st y+,temp
ldi temp,'='
st y+,temp
push yh
push yl
ldi xh,high(table_dspi)	;saved value, the effect changes dsp_i
ldi xl,low(table_dspi)
call eeprom_read
	clr fbin2
	clr fbin1
	mov fbin0,temp
call bin3bcd
pop yl
pop yh
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp
ldi temp,0xff
st y,temp
call tx1_send_buf
ret
pc_exe:
call pc1_exe
call pc2_exe
call pc3_exe
call pc4_exe
ret
set_clock:
ldi zl,low(blu_buf+1)
ldi zh,high(blu_buf+1)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z+
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
sts _hour,temp
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z+
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
sts _min,temp
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z+
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
sts _sec,temp
adiw z,1
ld temp,z+
sts day_bcd,temp
ld temp,z+
sts day_bcd+1,temp
ld temp,z+
sts month_bcd,temp
ld temp,z+
sts month_bcd+1,temp
ld temp,z+
sts year_bcd,temp
ld temp,z
sts year_bcd+1,temp
call send_okbl
ret

;----------------------------------mode_chg: a new display mode was selected
; clears the whole display if it was showing 2x16 text (also a program),
; and ends a running program so the new mode is shown at once
mode_chg:
cli
lds temp,flag_reg2
sbr temp,0x20			;x_int
sts flag_reg2,temp
sei
lds temp,dsp_st16reg0
andi temp,0b10010000	;lnu scroll&txt
brne mode_chg_clr
lds temp,dsp_st16reg1
sbrs temp,lnu_rsena
ret
mode_chg_clr:
call dsp_clr
ret

string:
ldi zl,low(blu_buf+2)
ldi zh,high(blu_buf+2)
ld temp,z+
;cpi temp,'b'
;breq ln_b
cpi temp,'u'
breq ln_u
;cpi temp,'m'
;breq ln_m
;cpi temp,'d'
;breq ln_d
andi temp,0x0f
cpi temp,1
breq ln1_blu
cpi temp,2
breq ln2_blu
;cpi temp,3
;breq ln3_blu
;cpi temp,4
;breq ln4_blu
;cpi temp,5
;breq ln5_blu
;cpi temp,6
;breq ln6_blu
call send_erbl
ret
ln1_blu:
jmp ln1_bluexe
ln2_blu:
jmp ln2_bluexe
ln3_blu:
jmp ln3_bluexe
ln4_blu:
jmp ln4_bluexe
ln5_blu:
jmp ln5_bluexe
ln6_blu:
jmp ln6_bluexe
ln_u:
jmp lnu_bluexe
ln_m:
jmp lnm_bluexe
ln_d:
jmp lnd_bluexe
ln_b:
ld temp,z
cpi temp,'u'
breq lnb_u
cpi temp,'d'
breq lnb_d
cpi temp,'3'
breq lnb_3
call send_erbl
ret
lnb_u:
jmp lnbu_bluexe
lnb_d:
jmp lnbd_bluexe
lnb_3:
jmp lnb3_bluexe


lnbu_bluexe:
ldi zl,low(blu_buf+5)
ldi zh,high(blu_buf+5)
ld temp,z
cpi temp,'r'
breq lnbu_rscroll
cpi temp,'l'
breq lnbu_scroll
cpi temp,'t'
breq lnbu_txtdsp
call send_erbl
ret
lnbu_rscroll:
call send_okbl
jmp lnbu_rscroll_exe
lnbu_txtdsp:
call send_okbl
jmp lnbu_txt
;---------------------------------------------------
lnbu_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b11011001		;lnu-m scroll&txt off
sbr temp,0x02			;lnbu scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11110111		;lnbu-d txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b11110000		;ln1-4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b11110000		;ln1-4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b11110000		;ln1-4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b11110000		;ln1-4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b11110000		;ln1-4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b11110000		;ln1-4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+7)
ldi zh,high(blu_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedbu_ok
call send_erbl
ret
speedbu_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eelnbu:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,202
breq lnbu_bufovf
cpi temp,0x0d
brne write_eelnbu
lnbu_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln16x32u
ret
;---------------------------------------------------
lnbu_rscroll_exe:
lds temp,dsp_st16reg0
cbr temp,0b11011011		;lnu-m scroll&txt off
;sbr temp,0x02			;lnbu-d scroll off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11110011		;lnbu-d txt off
sbr temp,0x04			;lnbu rscroll on
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b11110000		;ln1-4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b11110000		;ln1-4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b11110000		;ln1-4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b11110000		;ln1-4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b11110000		;ln1-4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b11110000		;ln1-4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+7)
ldi zh,high(blu_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedbur_ok
call send_erbl
ret
speedbur_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eelnbur:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnbur_bufovf
cpi temp,0x0d
brne write_eelnbur
lnbur_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln16x32ur
ret
;----------------------------------------------
lnbu_txt:
lds temp,dsp_st16reg0
cbr temp,0b11011011		;lnu-m scroll&txt off
;cbr temp,0x02			;lnbu scroll off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01110111		;lnbd txt off
sbr temp,0x80			;lnbu txt on
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b11110000		;ln1-4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b11110000		;ln1-4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b11110000		;ln1-4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b11110000		;ln1-4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b11110000		;ln1-4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b11110000		;ln1-4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+7)
ldi yh,high(blu_buf+7)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
ldi temp2,9
write_eetlnbu:
ld temp,y+
call eeprom_write
adiw x,1
dec temp2
tst temp2
breq lnbu_eof
cpi temp,0x0d
brne write_eetlnbu
lnbu_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call lnbu_txt_dsp
ret
;---------------------------------------------------
lnbd_bluexe:
ldi zl,low(blu_buf+5)
ldi zh,high(blu_buf+5)
ld temp,z
cpi temp,'r'
breq lnbd_rscroll
cpi temp,'l'
breq lnbd_scroll
cpi temp,'t'
breq lnbd_txtdsp
call send_erbl
ret
lnbd_txtdsp:
call send_okbl
jmp lnbd_txt
lnbd_rscroll:
call send_okbl
jmp lnbd_rscroll_exe
;---------------------------------------------------
lnbd_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b01101110		;lnm-d scroll&txt off
sbr temp,0x01			;lnbd scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11011110		;lnbu-d txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b00111100		;ln3-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b00111100		;ln3-6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b00111100		;ln3-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b00111100		;ln3-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b00111100		;ln3-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b00111100		;ln3-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+7)
ldi zh,high(blu_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedbd_ok
call send_erbl
ret
speedbd_ok:
sts ln3_speed,temp
ldi xh,high(eeln3_speed)
ldi xl,low(eeln3_speed)
call eeprom_write
ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_ln3txt)
ldi xl,low(table_ln3txt)
clr temp2
write_eelnbd:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnbd_bufovf
cpi temp,0x0d
brne write_eelnbd
lnbd_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln16x32d
ret
;----------------------------------------------
lnbd_rscroll_exe:
lds temp,dsp_st16reg0
cbr temp,0b01101111		;lnm-d scroll&txt off
;sbr temp,0x02			;lnbu-d scroll off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11011100		;lnbu-d txt off
sbr temp,0x02			;lnbd rscroll on
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b00111100		;ln3-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b00111100		;ln3-6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b00111100		;ln3-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b00111100		;ln3-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b00111100		;ln3-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b00111100		;ln3-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+7)
ldi zh,high(blu_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedbdr_ok
call send_erbl
ret
speedbdr_ok:
sts ln3_speed,temp
ldi xh,high(eeln3_speed)
ldi xl,low(eeln3_speed)
call eeprom_write
ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_ln3txt)
ldi xl,low(table_ln3txt)
clr temp2
write_eelnbdr:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnbdr_bufovf
cpi temp,0x0d
brne write_eelnbdr
lnbdr_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln16x32dr
ret
;----------------------------------------------
lnbd_txt:
lds temp,dsp_st16reg0
cbr temp,0b01101111		;lnm-d scroll&txt off
;cbr temp,0x01			;lnbd scroll off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10011111		;lnbu txt off
sbr temp,0x40			;lnbd txt on
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b00111100		;ln3-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b00111100		;ln3-6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b00111100		;ln3-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b00111100		;ln3-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b00111100		;ln3-6 off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b00111100		;ln3-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+7)
ldi yh,high(blu_buf+7)
ldi xh,high(table_ln3text)
ldi xl,low(table_ln3text)
ldi temp2,9
write_eetlnbd:
ld temp,y+
call eeprom_write
adiw x,1
dec temp2
tst temp2
breq lnbd_eof
cpi temp,0x0d
brne write_eetlnbd
lnbd_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call lnbd_txt_dsp
ret
;-------------------------------------------------------
lnb3_bluexe:
ldi zl,low(blu_buf+5)
ldi zh,high(blu_buf+5)
ld temp,z
cpi temp,'l'
breq lnb3_scroll
cpi temp,'r'
breq lnb3_rscroll
call send_erbl
ret
lnb3_rscroll:
jmp lnb3_rscroll_exe

lnb3_scroll:
call send_okbl
lds temp,dsp_st16reg0
clr temp				;lnu-d scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
clr temp				;lnbu-d txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
sbr temp,0b10000000				;lnbg scroll on
cbr temp,0b01000000				;lnbg reverse scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b11111100		;ln1-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b11111100		;ln1-6 reverse scroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b11111100		;ln1-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b11111100		;ln1-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b11111100		;ln1-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b11111100		;ln1-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+7)
ldi zh,high(blu_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedbg_ok
call send_erbl
ret
speedbg_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eelnbg:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnbg_bufovf
cpi temp,0x0d
brne write_eelnbg
lnbg_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln24x48
ret

lnb3_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
clr temp				;lnu-d scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
clr temp				;lnbu-d txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
sbr temp,0b01000000				;lnbg rscroll on
cbr temp,0b10000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b11111100		;ln1-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b11111100		;ln1-6 reverse scroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b11111100		;ln1-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b11111100		;ln1-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b11111100		;ln1-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b11111100		;ln1-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+7)
ldi zh,high(blu_buf+7)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedbgr_ok
call send_erbl
ret
speedbgr_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eelnbgr:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnbgr_bufovf
cpi temp,0x0d
brne write_eelnbgr
lnbgr_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln24x48r
ret
;----------------------------------------------------------
lnu_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq lnu_scroll
cpi temp,'r'
breq lnu_rscroll
cpi temp,'t'
breq lnu_txtdsp
call send_erbl
ret
lnu_rscroll:
jmp lnu_rscroll_exe
lnu_txtdsp:
jmp lnu_txt
;---------------------------------------------------------------
lnu_scroll:
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedu_ok
call send_erbl
ret
speedu_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eelnu:
ld temp,y+
cpi temp,0xe2
brne skip5lnul
adiw y,5
;subi temp2,-5
skip5lnul:
cpi temp,0x3f
brne skip2lnul
ld temp3,y
cpi temp3,0x3f
brne skip2lnul
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2lnul:
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
brsh lnu_bufovf
cpi temp,0x0d
brne write_eelnu
cpi temp2,6
brlo lnu_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call set_lnu_le
call load_lnu
ret
lnu_bufovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eelnuovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eelnuovf
sbiw x,1
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_err200bl
ret
lnu_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
ldi yh,high(table_ln1txt)
ldi yl,low(table_ln1txt)
write_eelnuund:
elpm temp,z+
call eeprom_write
adiw x,1
push xh
push xl
movw x,y
call eeprom_write
adiw y,1
pop xl
pop xh
cpi temp,0xff
brne write_eelnuund
sbiw x,1
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_err201bl
ret
set_lnu_le:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b00010010				;lnbu scroll&txt off
sbr temp,0x80					;lnu scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100				;lnbu txt off !!!!!!!!!!!!!!!!!!!!!!!!!!!
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0xc0		;ln1-2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0xc0		;ln1-2 rscroll off !!!!!!!!!!!!!!!!!!!!!!!!!
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0xc0		;ln1-2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0xc0		;ln1-2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0xc0		;ln1-2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0xc0		;ln1-2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
call send_okbl
ret
;---------------------------------------------------------------
lnu_rscroll_exe:
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedur_ok
call send_erbl
ret
speedur_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eelnur:
ld temp,y+
cpi temp,0xe2
brne skip5lnur
adiw y,5
;subi temp2,-5
skip5lnur:
cpi temp,0x3f
brne skip2lnur
ld temp3,y
cpi temp3,0x3f
brne skip2lnur
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2lnur:
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq lnur_bufovf
cpi temp,0x0d
brne write_eelnur
cpi temp2,6
brlo lnur_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call set_lnu_re
call load_lnur
ret
lnur_bufovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eelnurovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eelnurovf
sbiw x,1
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_err200bl
ret
lnur_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
ldi yh,high(table_ln1txt)
ldi yl,low(table_ln1txt)
write_eelnurund:
elpm temp,z+
call eeprom_write
adiw x,1
push xh
push xl
movw x,y
call eeprom_write
adiw y,1
pop xl
pop xh
cpi temp,0xff
brne write_eelnurund
sbiw x,1
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_err201bl
ret
set_lnu_re:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbu scroll&txt off
;sbr temp,0x80			;lnu scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10000100		;lnbu txt off
sbr temp,0x20
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0xc0		;ln1-2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0xc0		;ln1-2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0xc0		;ln1-2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0xc0		;ln1-2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0xc0		;ln1-2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0xc0		;ln1-2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
call send_okbl
ret
;-----------------------------------------------------------
lnu_txt:
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
clr temp2
write_eetlnu:
ld temp,y+
cpi temp,0xe2
brne skip5lnut
adiw y,5
;subi temp2,-5
skip5lnut:
cpi temp,0x3f
brne skip2lnut
ld temp3,y
cpi temp3,0x3f
brne skip2lnut
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2lnut:
call eeprom_write
adiw x,1
inc temp2
cpi temp2,6
brge lnu_txt_ovf
cpi temp,0x0d
brne write_eetlnu
cpi temp2,1
breq lnu_txt_und
sbiw x,1
ldi temp,0xff
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_okbl
ret
lnu_txt_ovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eelnutovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eelnutovf
sbiw x,1
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_err200bl
ret
lnu_txt_und:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eelnutund:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eelnutund
sbiw x,1
call eeprom_write
call lnu_txt_e
call lnu_txt_dsp
call send_err201bl
ret
lnu_txt_e:
call mode_chg
call dsp_clr		;a shorter text must not leave old characters
lds temp,dsp_s8regr
cbr temp,0xc0		;ln1-2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_st16reg0
cbr temp,0b10000010		;lnbu scroll&txt off
sbr temp,0x10		;lnu txt on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100
;cbr temp,0x80		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0xc0		;ln1-2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0xc0		;ln1-2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0xc0		;ln1-2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0xc0		;ln1-2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0xc0		;ln1-2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;----------------------------------------------------------
lnm_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq lnm_scroll
cpi temp,'r'
breq lnm_rscroll
cpi temp,'t'
breq lnm_txtdsp
call send_erbl
ret
lnm_rscroll:
jmp lnm_rscroll_exe
lnm_txtdsp:
call send_okbl
jmp lnm_txt
;---------------------------------------------------------------
lnm_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b00001011		;lnbu-d scroll&txt off
sbr temp,0x40		;lnm scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11000000		;lnbu-d txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b00110000		;ln3-4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b00110000		;ln3-4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b00110000		;ln3-4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b00110000		;ln3-4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b00110000		;ln3-4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedm_ok
call send_erbl
ret
speedm_ok:
sts ln3_speed,temp
ldi xh,high(eeln3_speed)
ldi xl,low(eeln3_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln3txt)
ldi xl,low(table_ln3txt)
clr temp2
write_eelnm:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnm_bufovf
cpi temp,0x0d
brne write_eelnm
lnm_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_lnm
ret
;---------------------------------------------------------------
lnm_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b01001011		;lnbu-d scroll&txt off
;sbr temp,0x40			;lnm scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11000110		;lnbu-d txt off
sbr temp,0x10
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b00110000		;ln3-4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0b00110000		;ln3-4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b00110000		;ln3-4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b00110000		;ln3-4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b00110000		;ln3-4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b00110000		;ln3-4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedmr_ok
call send_erbl
ret
speedmr_ok:
sts ln3_speed,temp
ldi xh,high(eeln3_speed)
ldi xl,low(eeln3_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln3txt)
ldi xl,low(table_ln3txt)
clr temp2
write_eelnmr:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnmr_bufovf
cpi temp,0x0d
brne write_eelnmr
lnmr_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_lnmr
ret
;-----------------------------------------------------------
lnm_txt:
lds temp,dsp_st16reg0
cbr temp,0b01000011		;lnbu-d scroll&txt off
sbr temp,0x08		;lnm txt on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11000000		;lnbu-d txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0b00110000		;ln3-4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0b00110000		;ln3-4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0b00110000		;ln3-4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0b00110000		;ln3-4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0b00110000		;ln3-4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln3text)
ldi xl,low(table_ln3text)
ldi temp2,9
write_eetlnm:
ld temp,y+
call eeprom_write
adiw x,1
dec temp2
tst temp2
breq lnm_eof
cpi temp,0x0d
brne write_eetlnm
lnm_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call lnm_txt_dsp
ret
;-----------------------------------------------------
lnd_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq lnd_scroll
cpi temp,'r'
breq lnd_rscroll
cpi temp,'t'
breq lnd_txtdsp
call send_erbl
ret
lnd_rscroll:
jmp lnd_rscroll_exe
lnd_txtdsp:
call send_okbl
jmp lnd_txt
;------------------------------------------------------
lnd_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0x05		;lnbd scroll&txt off
sbr temp,0x20		;lnd scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0x40		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x0c		;ln5-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x0c		;ln5-6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x0c		;ln5-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x0c		;ln5-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x0c		;ln5-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x0c		;ln5-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speedd_ok
call send_erbl
ret
speedd_ok:
sts ln5_speed,temp
ldi xh,high(eeln5_speed)
ldi xl,low(eeln5_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln5txt)
ldi xl,low(table_ln5txt)
clr temp2
write_eelnd:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lnd_bufovf
cpi temp,0x0d
brne write_eelnd
lnd_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_lnd
ret
;------------------------------------------------------
lnd_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
;sbr temp,0x20			;lnd scroll on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01000010		;lnbd txt off
sbr temp,0x08
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x0c		;ln5-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x0c		;ln5-6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x0c		;ln5-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x0c		;ln5-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x0c		;ln5-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x0c		;ln5-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speeddr_ok
call send_erbl
ret
speeddr_ok:
sts ln5_speed,temp
ldi xh,high(eeln5_speed)
ldi xl,low(eeln5_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln5txt)
ldi xl,low(table_ln5txt)
clr temp2
write_eelndr:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq lndr_bufovf
cpi temp,0x0d
brne write_eelndr
lndr_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_lndr
ret
;------------------------------------------------------
lnd_txt:
lds temp,dsp_st16reg0
cbr temp,0x21		;lnbd scroll&txt off
sbr temp,0x04		;lnd txt on
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0x40		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x0c		;ln5-6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x0c		;ln5-6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x0c		;ln5-6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x0c		;ln5-6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x0c		;ln5-6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln5text)
ldi xl,low(table_ln5text)
ldi temp2,9
write_eetlnd:
ld temp,y+
call eeprom_write
adiw x,1
dec temp2
tst temp2
breq lnd_eof
cpi temp,0x0d
brne write_eetlnd
lnd_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call lnd_txt_dsp
ret
;------------------------------------------------------------------------
;----------------------------------get_chr: next character of a received text
; E2 (first byte of the heart emoji) skips its other 5 bytes, ?? is the smiley E3
; Input: Y, output: temp, Y behind the character. Uses temp3
get_chr:
ld temp,y+
cpi temp,0xe2
brne get_chr_q
adiw y,5
ret
get_chr_q:
cpi temp,0x3f
brne get_chr_x
ld temp3,y
cpi temp3,0x3f
brne get_chr_x
ldi temp,0xe3
adiw y,1
get_chr_x:
ret

ln1_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq ln1_scroll
cpi temp,'r'
breq ln1_rscroll
cpi temp,'t'
breq ln1_txtdsp
cpi temp,'c'
breq ln1_tempd
cpi temp,'o'
breq ln1_clk
cpi temp,'d'
breq ln1_date
cpi temp,'e'
breq ln1_ef
cpi temp,'i'
breq ln1_inv
call send_erbl
ret
ln1_rscroll:
jmp ln1_rscroll_exe
ln1_date:
call send_okbl
jmp ln1_datexe
ln1_clk:
call send_okbl
jmp ln1_clkexe
ln1_tempd:
call send_okbl
jmp ln1_tempexe
ln1_txtdsp:
jmp ln1_txt
ln1_ef:
jmp ln1_efexe
ln1_inv:
jmp ln1_invexe
;---------------------------------------------------------
ln1_scroll:
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed1_ok
call send_erbl
ret
speed1_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eeln1:
call get_chr
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq ln1_bufovf
cpi temp,0x0d
brne write_eeln1
cpi temp2,11
brlo ln1_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_le
call load_ln1
ret
ln1_bufovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eeln1ovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln1ovf
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_err200bl
ret
ln1_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
ldi yh,high(table_ln1txt)
ldi yl,low(table_ln1txt)
write_eeln1und:
elpm temp,z+
call eeprom_write
adiw x,1
push xh
push xl
movw x,y
call eeprom_write
adiw y,1
pop xl
pop xh
cpi temp,0xff
brne write_eeln1und
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_err201bl
ret
ln1_le:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnu-lnbu scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
sbr temp,0x80		;ln1 scroll on
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x80		;ln1 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x80		;ln1 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x80		;ln1 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x80		;ln1 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x80		;ln1 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
call send_okbl
ret
;---------------------------------------------------
ln1_rscroll_exe:
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed1r_ok
call send_erbl
ret
speed1r_ok:
sts ln1_speed,temp
ldi xh,high(eeln1_speed)
ldi xl,low(eeln1_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln1txt)
ldi xl,low(table_ln1txt)
clr temp2
write_eeln1r:
call get_chr
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq ln1r_bufovf
cpi temp,0x0d
brne write_eeln1r
cpi temp2,11
brlo ln1r_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_re
call load_ln1r
ret
ln1r_bufovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eeln1rovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln1rovf
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_err200bl
ret
ln1r_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
ldi yh,high(table_ln1txt)
ldi yl,low(table_ln1txt)
write_eeln1rund:
elpm temp,z+
call eeprom_write
adiw x,1
push xh
push xl
movw x,y
call eeprom_write
adiw y,1
pop xl
pop xh
cpi temp,0xff
brne write_eeln1rund
sbiw x,1
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_err201bl
ret
ln1_re:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnu-lnbu scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x80		;ln1 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
sbr temp,0x80		;ln1 rscroll on
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x80		;ln1 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x80		;ln1 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x80		;ln1 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x80		;ln1 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
call send_okbl
ret
;------------------------------------------------------
ln1_txt:
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
clr temp2
write_eetln1:
call get_chr
call eeprom_write
inc temp2
cpi temp2,10
breq wrln1_eof
adiw x,1
cpi temp,0x0d
brne write_eetln1
cpi temp2,1
breq ln1t_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_okbl
ret
wrln1_eof:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eeln1tovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln1tovf
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_err200bl
ret
ln1t_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln1text)
ldi xl,low(table_ln1text)
write_eeln1tund:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln1tund
sbiw x,1
call eeprom_write
call ln1_txt_e
call ln1_txt_dsp
call send_err201bl
ret
ln1_txt_e:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x80		;ln1 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x80		;ln1 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
sbr temp,0x80		;ln1 txt on
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x80		;ln1 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x80		;ln1 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x80		;ln1 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;-------------------------------------------------------------
ln1_tempexe:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x80		;ln1 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x80		;ln1 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x80		;ln1 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
sbr temp,0x80		;ln1 temp on
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x80		;ln1 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x80		;ln1 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------------
ln1_clkexe:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x80		;ln1 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x80		;ln1 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x80		;ln1 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x80		;ln1 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
sbr temp,0x80		;ln1 clk on
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x80		;ln1 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------------
ln1_datexe:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x80		;ln1 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x80		;ln1 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x80		;ln1 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x80		;ln1 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x80		;ln1 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
sbr temp,0x80		;ln1 date on
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
; effect switched: lines without effect go back to the saved brightness
eff_restore:
ldi temp,0x0a			;intensity
sts max7291_adr,temp
ldi xh,high(table_dspi)
ldi xl,low(table_dspi)
call eeprom_read
sts max7291_data,temp
lds temp2,dsp_effreg
andi temp2,0xc0			;ln1-2 effect
brne eff_rest_ln
sts dsp_i,temp			;no effect left
eff_rest_ln:
call send_16b16
lds temp,dsp_effreg
sbrs temp,ln1_eff
call ln1_en
sbrs temp,ln2_eff
call ln2_en
ret
; effect or invert switched on or off for one line, both lines if 2x16 is the saved mode
; Input: temp = dsp_effreg or dsp_invreg, temp2 = bit of the line. Output: temp. Uses temp3
line_toggle:
push temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_read
andi temp,0b10010000	;lnu scroll&txt
mov temp3,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_read
sbrc temp,lnu_rsena
ldi temp3,1
pop temp
tst temp3
brne line_tog_big
eor temp,temp2
ret
line_tog_big:
mov temp2,temp
andi temp,0x3f			;both off
andi temp2,0xc0
brne line_tog_x
ori temp,0xc0			;both on
line_tog_x:
ret
; invert switched: static texts are drawn again now, clock, date and temperature with the
; next refresh, scrolling text with its next step
inv_redraw:
call ln1_txt_dsp
call ln2_txt_dsp
call lnu_txt_dsp
cli
lds temp,flag_reg0
sbr temp,0x01			;refresh_scr
sts flag_reg0,temp
sei
ret
ln1_efexe:
call send_okbl
ldi temp2,0x80		;ln1
lds temp,dsp_effreg
call line_toggle
sts dsp_effreg,temp
ldi xh,high(table_dsp_effreg)
ldi xl,low(table_dsp_effreg)
call eeprom_write
call eff_restore
ret
ln1_invexe:
call send_okbl
ldi temp2,0x80		;ln1
lds temp,dsp_invreg
call line_toggle
sts dsp_invreg,temp
ldi xh,high(table_dsp_invreg)
ldi xl,low(table_dsp_invreg)
call eeprom_write
call inv_redraw
ret
;-----------------------------------------------------------------
ln2_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq ln2_scroll
cpi temp,'r'
breq ln2_rscroll
cpi temp,'t'
breq ln2_txtdsp
cpi temp,'c'
breq ln2_tempd
cpi temp,'o'
breq ln2_clk
cpi temp,'d'
breq ln2_date
cpi temp,'e'
breq ln2_ef
cpi temp,'i'
breq ln2_inv
call send_erbl
ret
ln2_rscroll:
jmp ln2_rscroll_exe
ln2_date:
call send_okbl
jmp ln2_datexe
ln2_clk:
call send_okbl
jmp ln2_clkexe
ln2_tempd:
call send_okbl
jmp ln2_tempexe
ln2_txtdsp:
jmp ln2_txt
ln2_ef:
jmp ln2_efexe
ln2_inv:
jmp ln2_invexe
;----------------------------------------------------------------
ln2_scroll:
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed2_ok
call send_erbl
ret
speed2_ok:
sts ln2_speed,temp
ldi xh,high(eeln2_speed)
ldi xl,low(eeln2_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln2txt)
ldi xl,low(table_ln2txt)
clr temp2
write_eeln2:
call get_chr
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq ln2_bufovf
cpi temp,0x0d
brne write_eeln2
cpi temp2,11
brlo ln2_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln2_e
call load_ln2
ret
ln2_bufovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
write_eeln2ovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln2ovf
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_err200bl
ret
ln2_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
ldi yh,high(table_ln2txt)
ldi yl,low(table_ln2txt)
write_eeln2und:
elpm temp,z+
call eeprom_write
adiw x,1
push xh
push xl
movw x,y
call eeprom_write
adiw y,1
pop xl
pop xh
cpi temp,0xff
brne write_eeln2und
sbiw x,1
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_err201bl
ret
ln2_e:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
sbr temp,0x40		;ln2 scroll on
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x40		;ln2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x40		;ln2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x40		;ln2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x40		;ln2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x40		;ln2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
call send_okbl
ret
;-------------------------------------------------------
ln2_rscroll_exe:
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed2r_ok
call send_erbl
ret
speed2r_ok:
sts ln2_speed,temp
ldi xh,high(eeln2_speed)
ldi xl,low(eeln2_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln2txt)
ldi xl,low(table_ln2txt)
clr temp2
write_eeln2r:
call get_chr
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq ln2r_bufovf
cpi temp,0x0d
brne write_eeln2r
cpi temp2,11
brlo ln2r_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln2r_e
call load_ln2r
ret
ln2r_bufovf:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
write_eeln2rovf:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln2rovf
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_err200bl
ret
ln2r_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
ldi yh,high(table_ln2txt)
ldi yl,low(table_ln2txt)
write_eeln2rund:
elpm temp,z+
call eeprom_write
adiw x,1
push xh
push xl
movw x,y
call eeprom_write
adiw y,1
pop xl
pop xh
cpi temp,0xff
brne write_eeln2rund
sbiw x,1
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_err201bl
ret
ln2r_e:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x40		;ln2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
sbr temp,0x40		;ln2 rscroll on
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x40		;ln2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x40		;ln2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x40		;ln2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x40		;ln2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
call send_okbl
ret
;------------------------------------------------------------
ln2_txt:
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
clr temp2
write_eetln2:
call get_chr
call eeprom_write
inc temp2
cpi temp2,10
breq wrln2_eof
adiw x,1
cpi temp,0x0d
brne write_eetln2
cpi temp2,1
breq ln2t_bufund
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_okbl
ret
wrln2_eof:
ldi zl,byte3(table_200err*2)
out RAMPZ,ZL
ldi zh,high(table_200err*2)
ldi zl,low(table_200err*2)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
write_eeln2eof:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln2eof
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_err200bl
ret
ln2t_bufund:
ldi zl,byte3(table_201err*2)
out RAMPZ,ZL
ldi zh,high(table_201err*2)
ldi zl,low(table_201err*2)
ldi xh,high(table_ln2text)
ldi xl,low(table_ln2text)
write_eeln2tund:
elpm temp,z+
call eeprom_write
adiw x,1
cpi temp,0xff
brne write_eeln2tund
sbiw x,1
call eeprom_write
call ln2_txt_e
call ln2_txt_dsp
call send_err201bl
ret
ln2_txt_e:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x40		;ln2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x40		;ln2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
sbr temp,0x40		;ln2 txt on
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x40		;ln2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x40		;ln2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x40		;ln2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;-----------------------------------------------------------
ln2_tempexe:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x40		;ln2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x40		;ln2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x40		;ln2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
sbr temp,0x40		;ln2 temp on
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x40		;ln2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x40		;ln2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;---------------------------------------------------
ln2_clkexe:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x40		;ln2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x40		;ln2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x40		;ln2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x40		;ln2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
sbr temp,0x40		;ln2 clk on
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x40		;ln2 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;---------------------------------------------------
ln2_datexe:
call mode_chg
lds temp,dsp_st16reg0
cbr temp,0b10010010			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b10100100			;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x40		;ln2 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x40		;ln2 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x40		;ln2 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x40		;ln2 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x40		;ln2 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
sbr temp,0x40		;ln2 date on
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
ln2_efexe:
call send_okbl
ldi temp2,0x40		;ln2
lds temp,dsp_effreg
call line_toggle
sts dsp_effreg,temp
ldi xh,high(table_dsp_effreg)
ldi xl,low(table_dsp_effreg)
call eeprom_write
call eff_restore
ret
ln2_invexe:
call send_okbl
ldi temp2,0x40		;ln2
lds temp,dsp_invreg
call line_toggle
sts dsp_invreg,temp
ldi xh,high(table_dsp_invreg)
ldi xl,low(table_dsp_invreg)
call eeprom_write
call inv_redraw
ret
;------------------------------------------------------
ln3_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq ln3_scroll
cpi temp,'r'
breq ln3_rscroll
cpi temp,'t'
breq ln3_txtdsp
cpi temp,'c'
breq ln3_tempd
cpi temp,'o'
breq ln3_clk
cpi temp,'d'
breq ln3_date
cpi temp,'e'
breq ln3_ef
cpi temp,'i'
breq ln3_inv
call send_erbl
ret
ln3_rscroll:
jmp ln3_rscroll_exe
ln3_date:
call send_okbl
jmp ln3_datexe
ln3_clk:
call send_okbl
jmp ln3_clkexe
ln3_tempd:
call send_okbl
jmp ln3_tempexe
ln3_txtdsp:
call send_okbl
jmp ln3_txt
ln3_ef:
jmp ln3_efexe
ln3_inv:
jmp ln3_invexe
;-------------------------------------------------------------
ln3_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110			;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
sbr temp,0x20		;ln3 scroll on
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x20		;ln3 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x20		;ln3 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x20		;ln3 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x20		;ln3 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x20		;ln3 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed3_ok
call send_erbl
ret
speed3_ok:
sts ln3_speed,temp
ldi xh,high(eeln3_speed)
ldi xl,low(eeln3_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln3txt)
ldi xl,low(table_ln3txt)
clr temp2
write_eeln3:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln3_bufovf
cpi temp,0x0d
brne write_eeln3
ln3_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln3
ret
;--------------------------------------------------
ln3_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b01001011		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x20		;ln3 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
sbr temp,0x20		;ln3 rscroll on
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x20		;ln3 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x20		;ln3 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x20		;ln3 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x20		;ln3 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed3r_ok
call send_erbl
ret
speed3r_ok:
sts ln3_speed,temp
ldi xh,high(eeln3_speed)
ldi xl,low(eeln3_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln3txt)
ldi xl,low(table_ln3txt)
clr temp2
write_eeln3r:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln3r_bufovf
cpi temp,0x0d
brne write_eeln3r
ln3r_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln3r
ret
;--------------------------------------------------
ln3_txt:
lds temp,dsp_st16reg0
cbr temp,0b01001011		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x20		;ln3 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x20		;ln3 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
sbr temp,0x20		;ln3 txt on
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x20		;ln3 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x20		;ln3 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x20		;ln3 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln3text)
ldi xl,low(table_ln3text)
clr temp2
write_eetln3:
ld temp,y+
call eeprom_write
inc temp2
cpi temp2,17
breq wrln3_eof
adiw x,1
cpi temp,0x0d
brne write_eetln3
wrln3_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln3_txt_dsp
ret
;-----------------------------------------------------
ln3_tempexe:
lds temp,dsp_st16reg0
cbr temp,0b01001011		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x20		;ln3 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x20		;ln3 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x20		;ln3 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
sbr temp,0x20		;ln3 temp on
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x20		;ln3 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x20		;ln3 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;---------------------------------------------------
ln3_clkexe:
lds temp,dsp_st16reg0
cbr temp,0b01001011		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x20		;ln3 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x20		;ln3 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x20		;ln3 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x20		;ln3 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
sbr temp,0x20		;ln3 clk on
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x20		;ln3 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;---------------------------------------------------
ln3_datexe:
lds temp,dsp_st16reg0
cbr temp,0b01001011		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x20		;ln3 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x20		;ln3 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x20		;ln3 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x20		;ln3 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x20		;ln3 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
sbr temp,0x20		;ln3 date on
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
ln3_efexe:
call send_okbl
lds temp,dsp_effreg
sbrc temp,ln3_eff
jmp ln3_ef0
sbr temp,0x20		;ln3 effect on
sbrs temp,ln3_eff
ln3_ef0:
cbr temp,0x20		;ln3 effect off
sts dsp_effreg,temp
ldi xh,high(table_dsp_effreg)
ldi xl,low(table_dsp_effreg)
call eeprom_write
ret
ln3_invexe:
call send_okbl
lds temp,dsp_invreg
sbrc temp,ln3_if
jmp ln3_inv0
sbr temp,0x20		;ln3 inv on
sbrs temp,ln3_if
ln3_inv0:
cbr temp,0x20		;ln3 inv off
sts dsp_invreg,temp
ldi xh,high(table_dsp_invreg)
ldi xl,low(table_dsp_invreg)
call eeprom_write
ret
;--------------------------------------------------------------
ln4_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq ln4_scroll
cpi temp,'r'
breq ln4_rscroll
cpi temp,'t'
breq ln4_txtdsp
cpi temp,'c'
breq ln4_tempd
cpi temp,'o'
breq ln4_clk
cpi temp,'d'
breq ln4_date
cpi temp,'e'
breq ln4_ef
cpi temp,'i'
breq ln4_inv
call send_erbl
ret
ln4_rscroll:
jmp ln4_rscroll_exe
ln4_date:
call send_okbl
jmp ln4_datexe
ln4_clk:
call send_okbl
jmp ln4_clkexe
ln4_tempd:
call send_okbl
jmp ln4_tempexe
ln4_txtdsp:
call send_okbl
jmp ln4_txt
ln4_ef:
jmp ln4_efexe
ln4_inv:
jmp ln4_invexe
;------------------------------------------------
ln4_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
sbr temp,0x10		;ln4 scroll on
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x10		;ln4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x10		;ln4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x10		;ln4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x10		;ln4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x10		;ln4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed4_ok
call send_erbl
ret
speed4_ok:
sts ln4_speed,temp
ldi xh,high(eeln4_speed)
ldi xl,low(eeln4_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln4txt)
ldi xl,low(table_ln4txt)
clr temp2
write_eeln4:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln4_bufovf
cpi temp,0x0d
brne write_eeln4
ln4_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln4
ret
;------------------------------------------------
ln4_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x10		;ln4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
sbr temp,0x10		;ln4 rscroll on
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x10		;ln4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x10		;ln4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x10		;ln4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x10		;ln4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed4r_ok
call send_erbl
ret
speed4r_ok:
sts ln4_speed,temp
ldi xh,high(eeln4_speed)
ldi xl,low(eeln4_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln4txt)
ldi xl,low(table_ln4txt)
clr temp2
write_eeln4r:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln4r_bufovf
cpi temp,0x0d
brne write_eeln4r
ln4r_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln4r
ret
;-----------------------------------------------------------
ln4_txt:
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x10		;ln4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x10		;ln4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
sbr temp,0x10		;ln4 txt on
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x10		;ln4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x10		;ln4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x10		;ln4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln4text)
ldi xl,low(table_ln4text)
clr temp2
write_eetln4:
ld temp,y+
call eeprom_write
inc temp2
cpi temp2,17
breq wrln4_eof
adiw x,1
cpi temp,0x0d
brne write_eetln4
wrln4_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln4_txt_dsp
ret
;-------------------------------------------------------------------
ln4_tempexe:
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x10		;ln4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x10		;ln4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x10		;ln4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
sbr temp,0x10		;ln4 temp on
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x10		;ln4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x10		;ln4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------
ln4_clkexe:
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x10		;ln4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x10		;ln4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x10		;ln4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x10		;ln4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
sbr temp,0x10		;ln4 clk on
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x10		;ln4 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------
ln4_datexe:
lds temp,dsp_st16reg0
cbr temp,0b01001011			;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b11010110		;lnbu txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x10		;ln4 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x10		;ln4 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x10		;ln4 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x10		;ln4 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x10		;ln4 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
sbr temp,0x10		;ln4 date on
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
ln4_efexe:
call send_okbl
lds temp,dsp_effreg
sbrc temp,ln4_eff
jmp ln4_ef0
sbr temp,0x10		;ln4 effect on
sbrs temp,ln4_eff
ln4_ef0:
cbr temp,0x10		;ln4 effect off
sts dsp_effreg,temp
ldi xh,high(table_dsp_effreg)
ldi xl,low(table_dsp_effreg)
call eeprom_write
ret
ln4_invexe:
call send_okbl
lds temp,dsp_invreg
sbrc temp,ln4_if
jmp ln4_inv0
sbr temp,0x10		;ln4 inv on
sbrs temp,ln4_if
ln4_inv0:
cbr temp,0x10		;ln4 inv off
sts dsp_invreg,temp
ldi xh,high(table_dsp_invreg)
ldi xl,low(table_dsp_invreg)
call eeprom_write
ret
;--------------------------------------------------------------
ln5_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq ln5_scroll
cpi temp,'r'
breq ln5_rscroll
cpi temp,'t'
breq ln5_txtdsp
cpi temp,'c'
breq ln5_tempd
cpi temp,'o'
breq ln5_clk
cpi temp,'d'
breq ln5_date
cpi temp,'e'
breq ln5_ef
cpi temp,'i'
breq ln5_inv
call send_erbl
ret
ln5_rscroll:
jmp ln5_rscroll_exe
ln5_date:
call send_okbl
jmp ln5_datexe
ln5_clk:
call send_okbl
jmp ln5_clkexe
ln5_tempd:
call send_okbl
jmp ln5_tempexe
ln5_txtdsp:
call send_okbl
jmp ln5_txt
ln5_ef:
jmp ln5_efexe
ln5_inv:
jmp ln5_invexe
;------------------------------------------------
ln5_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
sbr temp,0x08		;ln5 scroll on
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x08		;ln5 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x08		;ln5 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x08		;ln5 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x08		;ln5 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x08		;ln5 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed5_ok
call send_erbl
ret
speed5_ok:
sts ln5_speed,temp
ldi xh,high(eeln5_speed)
ldi xl,low(eeln5_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln5txt)
ldi xl,low(table_ln5txt)
clr temp2
write_eeln5:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln5_bufovf
cpi temp,0x0d
brne write_eeln5
ln5_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln5
ret
;------------------------------------------------
ln5_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x08		;ln5 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
sbr temp,0x08		;ln5 rscroll on
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x08		;ln5 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x08		;ln5 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x08		;ln5 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x08		;ln5 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed5r_ok
call send_erbl
ret
speed5r_ok:
sts ln5_speed,temp
ldi xh,high(eeln5_speed)
ldi xl,low(eeln5_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln5txt)
ldi xl,low(table_ln5txt)
clr temp2
write_eeln5r:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln5r_bufovf
cpi temp,0x0d
brne write_eeln5r
ln5r_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln5r
ret
;-----------------------------------------------------------
ln5_txt:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x08		;ln5 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x08		;ln5 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
sbr temp,0x08		;ln5 txt on
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x08		;ln5 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x08		;ln5 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x08		;ln5 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln5text)
ldi xl,low(table_ln5text)
clr temp2
write_eetln5:
ld temp,y+
call eeprom_write
inc temp2
cpi temp2,17
breq wrln5_eof
adiw x,1
cpi temp,0x0d
brne write_eetln5
wrln5_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln5_txt_dsp
ret
;-------------------------------------------------------------------
ln5_tempexe:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010			;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x08		;ln5 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x08		;ln5 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x08		;ln5 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
sbr temp,0x08		;ln5 temp on
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x08		;ln5 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x08		;ln5 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------
ln5_clkexe:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010			;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x08		;ln5 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x08		;ln5 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x08		;ln5 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x08		;ln5 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
sbr temp,0x08		;ln5 clk on
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x08		;ln5 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------
ln5_datexe:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x08		;ln5 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x08		;ln5 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x08		;ln5 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x08		;ln5 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x08		;ln5 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
sbr temp,0x08		;ln5 date on
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
ln5_efexe:
call send_okbl
lds temp,dsp_effreg
sbrc temp,ln5_eff
jmp ln5_ef0
sbr temp,0x08		;ln5 effect on
sbrs temp,ln5_eff
ln5_ef0:
cbr temp,0x08		;ln5 effect off
sts dsp_effreg,temp
ldi xh,high(table_dsp_effreg)
ldi xl,low(table_dsp_effreg)
call eeprom_write
ret
ln5_invexe:
call send_okbl
lds temp,dsp_invreg
sbrc temp,ln5_if
jmp ln5_inv0
sbr temp,0x08		;ln5 inv on
sbrs temp,ln5_if
ln5_inv0:
cbr temp,0x08		;ln5 inv off
sts dsp_invreg,temp
ldi xh,high(table_dsp_invreg)
ldi xl,low(table_dsp_invreg)
call eeprom_write
ret
;--------------------------------------------------------------
ln6_bluexe:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
ld temp,z
cpi temp,'l'
breq ln6_scroll
cpi temp,'r'
breq ln6_rscroll
cpi temp,'t'
breq ln6_txtdsp
cpi temp,'c'
breq ln6_tempd
cpi temp,'o'
breq ln6_clk
cpi temp,'d'
breq ln6_date
cpi temp,'e'
breq ln6_ef
cpi temp,'i'
breq ln6_inv
call send_erbl
ret
ln6_rscroll:
jmp ln6_rscroll_exe
ln6_date:
call send_okbl
jmp ln6_datexe
ln6_clk:
call send_okbl
jmp ln6_clkexe
ln6_tempd:
call send_okbl
jmp ln6_tempexe
ln6_txtdsp:
call send_okbl
jmp ln6_txt
ln6_ef:
jmp ln6_efexe
ln6_inv:
jmp ln6_invexe
;------------------------------------------------
ln6_scroll:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
sbr temp,0x04		;ln6 scroll on
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x04		;ln6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x04		;ln6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x04		;ln6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x04		;ln6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x04		;ln6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed6_ok
call send_erbl
ret
speed6_ok:
sts ln6_speed,temp
ldi xh,high(eeln6_speed)
ldi xl,low(eeln6_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln6txt)
ldi xl,low(table_ln6txt)
clr temp2
write_eeln6:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln6_bufovf
cpi temp,0x0d
brne write_eeln6
ln6_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln6
ret
;------------------------------------------------
ln6_rscroll_exe:
call send_okbl
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x04		;ln6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
sbr temp,0x04		;ln6 rscroll on
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x04		;ln6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x04		;ln6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x04		;ln6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x04		;ln6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi zl,low(blu_buf+6)
ldi zh,high(blu_buf+6)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,100
brlo speed6r_ok
call send_erbl
ret
speed6r_ok:
sts ln6_speed,temp
ldi xh,high(eeln6_speed)
ldi xl,low(eeln6_speed)
call eeprom_write
ldi yl,low(blu_buf+9)
ldi yh,high(blu_buf+9)
ldi xh,high(table_ln6txt)
ldi xl,low(table_ln6txt)
clr temp2
write_eeln6r:
ld temp,y+
call eeprom_write
adiw x,1
inc temp2
cpi temp2,200
breq ln6r_bufovf
cpi temp,0x0d
brne write_eeln6r
ln6r_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
call load_ln6r
ret
;-----------------------------------------------------------
ln6_txt:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x04		;ln6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x04		;ln6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
sbr temp,0x06		;ln6 txt on
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x04		;ln6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x04		;ln6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x04		;ln6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ldi yl,low(blu_buf+6)
ldi yh,high(blu_buf+6)
ldi xh,high(table_ln6text)
ldi xl,low(table_ln6text)
clr temp2
write_eetln6:
ld temp,y+
call eeprom_write
inc temp2
cpi temp2,17
breq wrln6_eof
adiw x,1
cpi temp,0x0d
brne write_eetln6
wrln6_eof:
sbiw x,1
ldi temp,0xff
call eeprom_write
call ln6_txt_dsp
ret
;-------------------------------------------------------------------
ln6_tempexe:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x04		;ln6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x04		;ln6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x04		;ln6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
sbr temp,0x04		;ln6 temp on
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x04		;ln6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x04		;ln6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------
ln6_clkexe:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x04		;ln6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x04		;ln6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x04		;ln6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x04		;ln6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
sbr temp,0x04		;ln6 clk on
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
cbr temp,0x04		;ln6 date off
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
;--------------------------------------------------------------
ln6_datexe:
lds temp,dsp_st16reg0
cbr temp,0b00100101		;lnbd scroll&txt off
sts dsp_st16reg0,temp
ldi xh,high(table_dsp_st16reg0)
ldi xl,low(table_dsp_st16reg0)
call eeprom_write
lds temp,dsp_st16reg1
cbr temp,0b01001010		;lnbd txt off
sts dsp_st16reg1,temp
ldi xh,high(table_dsp_st16reg1)
ldi xl,low(table_dsp_st16reg1)
call eeprom_write
lds temp,dsp_st16reg2
cbr temp,0b11000000				;lnbg scroll off
sts dsp_st16reg2,temp
ldi xh,high(table_dsp_st16reg2)
ldi xl,low(table_dsp_st16reg2)
call eeprom_write
lds temp,dsp_s8reg
cbr temp,0x04		;ln6 scroll off
sts dsp_s8reg,temp
ldi xh,high(table_dsp_s8reg)
ldi xl,low(table_dsp_s8reg)
call eeprom_write
lds temp,dsp_s8regr
cbr temp,0x04		;ln6 rscroll off
sts dsp_s8regr,temp
ldi xh,high(table_dsp_s8regr)
ldi xl,low(table_dsp_s8regr)
call eeprom_write
lds temp,dsp_t8reg
cbr temp,0x04		;ln6 txt off
sts dsp_t8reg,temp
ldi xh,high(table_dsp_t8reg)
ldi xl,low(table_dsp_t8reg)
call eeprom_write
lds temp,dsp_tempreg
cbr temp,0x04		;ln6 temp off
sts dsp_tempreg,temp
ldi xh,high(table_dsp_tempreg)
ldi xl,low(table_dsp_tempreg)
call eeprom_write
lds temp,dsp_clkreg
cbr temp,0x04		;ln6 clk off
sts dsp_clkreg,temp
ldi xh,high(table_dsp_clkreg)
ldi xl,low(table_dsp_clkreg)
call eeprom_write
lds temp,dsp_datereg
sbr temp,0x04		;ln6 date on
sts dsp_datereg,temp
ldi xh,high(table_dsp_datereg)
ldi xl,low(table_dsp_datereg)
call eeprom_write
ret
ln6_efexe:
call send_okbl
lds temp,dsp_effreg
sbrc temp,ln6_eff
jmp ln6_ef0
sbr temp,0x04		;ln4 effect on
sbrs temp,ln6_eff
ln6_ef0:
cbr temp,0x04		;ln4 effect off
sts dsp_effreg,temp
ldi xh,high(table_dsp_effreg)
ldi xl,low(table_dsp_effreg)
call eeprom_write
ret
ln6_invexe:
call send_okbl
lds temp,dsp_invreg
sbrc temp,ln6_if
jmp ln6_inv0
sbr temp,0x04		;ln6 inv on
sbrs temp,ln6_if
ln6_inv0:
cbr temp,0x04		;ln6 inv off
sts dsp_invreg,temp
ldi xh,high(table_dsp_invreg)
ldi xl,low(table_dsp_invreg)
call eeprom_write
ret

set_iall:
ldi zl,low(blu_buf+2)
ldi zh,high(blu_buf+2)
ld temp,z+
andi temp,0x0f
swap temp
sts blu_temp,temp
ld temp,z
andi temp,0x0f
lds temp2,blu_temp
or temp,temp2
mov fbcd0,temp
clr fbcd1
clr fbcd2
clr fbcd3
call bcd3bin
mov temp,tbin0
cpi temp,15
brsh ierr
sts dsp_i,temp
ldi xh,high(table_dspi)
ldi xl,low(table_dspi)
call eeprom_write
call dsp_seti
ret
ierr:
call send_erbl
ret

send_okbl:
call txc1_busy
ldi zl,byte3(table_bluok*2)
out RAMPZ,ZL
ldi zh,high(table_bluok*2)
ldi zl,low(table_bluok*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blok_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blok_loop
call tx1_send_buf
lds temp,flag_reg0
sbrs temp,demo_f
ret
delayms20 25
call txc1_busy
ldi zl,byte3(table_blunpsw*2)
out RAMPZ,ZL
ldi zh,high(table_blunpsw*2)
ldi zl,low(table_blunpsw*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blnpd_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blnpd_loop
call tx1_send_buf
ret

send_reset:
call txc1_busy
ldi zl,byte3(table_blureset*2)
out RAMPZ,ZL
ldi zh,high(table_blureset*2)
ldi zl,low(table_blureset*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blres_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blres_loop
call tx1_send_buf
ret

send_erbl:
call txc1_busy
ldi zl,byte3(table_blucmderr*2)
out RAMPZ,ZL
ldi zh,high(table_blucmderr*2)
ldi zl,low(table_blucmderr*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blerr_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blerr_loop
call tx1_send_buf
ret

send_err200bl:
call txc1_busy
ldi zl,byte3(table_err200blu*2)
out RAMPZ,ZL
ldi zh,high(table_err200blu*2)
ldi zl,low(table_err200blu*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blerr200_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blerr200_loop
call tx1_send_buf
ret

send_err201bl:
call txc1_busy
ldi zl,byte3(table_err201blu*2)
out RAMPZ,ZL
ldi zh,high(table_err201blu*2)
ldi zl,low(table_err201blu*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blerr201_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blerr201_loop
call tx1_send_buf
ret

send_thnxbl:
call txc1_busy
ldi zl,byte3(table_bluthnx*2)
out RAMPZ,ZL
ldi zh,high(table_bluthnx*2)
ldi zl,low(table_bluthnx*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blthnx_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blthnx_loop
call tx1_send_buf
ret

send_pswbl:
call txc1_busy
ldi zl,byte3(table_blupsw*2)
out RAMPZ,ZL
ldi zh,high(table_blupsw*2)
ldi zl,low(table_blupsw*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blpsw_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blpsw_loop
call tx1_send_buf
ret

send_version:
call dsp_clr
call txc1_busy
ldi zl,byte3(table_bluver*2)
out RAMPZ,ZL
ldi zh,high(table_bluver*2)
ldi zl,low(table_bluver*2)
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
blvers_loop:
elpm temp,z+
st y+,temp
cpi temp,0xff
brne blvers_loop
call tx1_send_buf
print_version:
ldi zl,byte3(table_ver1*2)
out RAMPZ,ZL
ldi zh,high(table_ver1*2)
ldi zl,low(table_ver1*2)
ldi yh,high(ln_str)
ldi yl,low(ln_str)
call ldv_ch
lds temp,dsp_8reg
sbr temp,0x80 ; ln1 putstring
sts dsp_8reg,temp
call print_str16
ldi zl,byte3(table_ver2*2)
out RAMPZ,ZL
ldi zh,high(table_ver2*2)
ldi zl,low(table_ver2*2)
ldi yh,high(ln_str)
ldi yl,low(ln_str)
call ldv_ch
lds temp,dsp_8reg
sbr temp,0x40 ; ln2 putstring
sts dsp_8reg,temp
call print_str16
/*
ldi zl,byte3(table_ver3*2)
out RAMPZ,ZL
ldi zh,high(table_ver3*2)
ldi zl,low(table_ver3*2)
ldi yh,high(ln_str)
ldi yl,low(ln_str)
call ldv_ch
lds temp,dsp_8reg
sbr temp,0x10 ; ln4 putstring
sts dsp_8reg,temp
call print_str16
ldi zl,byte3(table_ver4*2)
out RAMPZ,ZL
ldi zh,high(table_ver4*2)
ldi zl,low(table_ver4*2)
ldi yh,high(ln_str)
ldi yl,low(ln_str)
call ldv_ch
lds temp,dsp_8reg
sbr temp,0x08 ; ln5 putstring
sts dsp_8reg,temp
call print_str16
*/
ret

ldv_ch:
elpm temp,z+
st y+,temp
cpi temp,0xff
breq chv_eof
jmp ldv_ch
chv_eof:
ret

res_wait:
ldi xh,high(table_dspi)
ldi xl,low(table_dspi)
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0xff
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
adiw x,1
ldi temp,0x00
call eeprom_write
delayms20 10
call wdt_on
reset_trap:
nop
nop
jmp reset_trap

USART_Transmit:
; Wait for empty transmit buffer
lds temp2,UCSR1A
sbrs temp2,UDRE1
rjmp USART_Transmit
; Put data (r16) into buffer, sends the data
sts UDR1,temp
ret


;***************!!!!!!!!!!
clr_blu_sram:
clr temp
ldi yl,low(blu_buf)
ldi yh,high(blu_buf)
ldi xl,low(blu_buf+140)
ldi xh,high(blu_buf+140)
wipe_blu_sram:
st -x,temp
cp xl,yl
cpc xh,yh
brne wipe_blu_sram
ret 
;***************!!!!!!!!!!
clr_gps_sram:
clr temp
ldi yl,low(gps_buf)
ldi yh,high(gps_buf)
ldi xl,low(gps_buf+80)
ldi xh,high(gps_buf+80)
wipe_gps_sram:
st -x,temp
cp xl,yl
cpc xh,yh
brne wipe_gps_sram
ret 
;***************!!!!!!!!!!
WDT_on:
; Turn off global interrupt
cli
; Reset Watchdog Timer
wdr
; Start timed sequence
lds r16, WDTCSR
ori r16, (1<<WDCE) | (1<<WDE)
sts WDTCSR, r16
; -- Got four cycles to set the new values from here -
; Set new prescaler(time-out) value = 64K cycles (~0.5 s)
ldi r16, (1<<WDE) | (0<<WDP2) | (1<<WDP0) | (1<<WDP1)
sts WDTCSR, r16
; -- Finished setting new values, used 2 cycles -
; Turn on global interrupt
;sei
ret

WDT_off:
; Turn off global interrupt
cli
; Reset Watchdog Timer
wdr
; Clear WDRF in MCUSR
in r16, MCUSR
andi r16, ~(1<<WDRF)
out MCUSR, r16
; Write logical one to WDCE and WDE
; Keep old prescaler setting to prevent unintentional time-out
lds r16, WDTCSR
ori r16, (1<<WDCE) | (1<<WDE)
sts WDTCSR, r16
; Turn off WDT
ldi r16, (0<<WDE)
sts WDTCSR, r16
; Turn on global interrupt
;sei
ret

EEPROM_read:
; Wait for completion of previous write
sbic EECR,EEPE
rjmp EEPROM_read
; Set up address (r18:r17) in address register
out EEARH, xh
out EEARL, xl
; Start eeprom read by writing EERE
sbi EECR,EERE
; Read data from data register
in temp,EEDR
ret 
EEPROM_write:
; Wait for completion of previous write
sbic EECR,EEPE
rjmp EEPROM_write
; Set up address (r18:r17) in address register
out EEARH, xh
out EEARL, xl
; Write data (r16) to data register
out EEDR,temp
; Write logical one to EEMWE
sbi EECR,EEMPE
; Start eeprom write by setting EEWE
sbi EECR,EEPE
ret

.include "interrupts.inc"
.include "max7291.inc"
.include "prg.inc"
.include "ds18_routines.inc"
;.include "lcd_routines.inc"
;.include "i2c_clk_routines.inc"
.include "math_routines.inc"
.include "delay_routines.inc"
.include "lcd_strings.inc"
.include "ascii_table.inc"
.include "image_table.inc"
.include "graphics_lib64x16.inc"

.include "eeprom_seg.inc"

