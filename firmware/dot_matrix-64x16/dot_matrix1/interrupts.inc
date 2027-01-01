/*
 * interrupts.inc
 *
 *  Created: 1/1/2023 4:48:48 PM
 *   Author: Janos
 */ 

USART1_UDRE:
push temp
in temp,sreg
push temp
push temp2
push temp3
push xl
push xh
;-----------------------------
	sbi portb,led_
;-----------------------------

lds temp,ble_cnt
inc temp
sts ble_cnt,temp
cpi temp,22
brne ble_mtu
clr temp
sts ble_cnt,temp
; Assembly code auto-generated
; by utility from Bret Mulvey
; Delay 319 996 cycles
; 18ms 999us 800 0/1 ns
; at 20 MHz
    ldi  temp, 2
    ldi  temp2, 212
    ldi  temp3, 132
tL1: dec  temp3
    brne tL1
    dec  temp2
    brne tL1
    dec  temp
    brne tL1
ble_mtu:
lds xl,blutx1_ptr
lds xh,blutx1_ptr+1
ld temp,x+
cpi temp,0xff
breq buf_eof
sts UDR1,temp
sts blutx1_ptr,xl
sts blutx1_ptr+1,xh

jmp udre_exit
buf_eof:
ldi temp,0b11011000
sts ucsr1b,temp
lds temp,flag_reg2
sbr temp,0x02			;txc1_bufcomplete set
sts flag_reg2,temp
udre_exit:

pop xh
pop xl
pop temp3
pop temp2
pop temp
out sreg,temp
pop temp
reti

USART1_TXC:
push temp
in temp,sreg
push temp
;-----------------------------
	sbi portb,led_
;-----------------------------
lds temp,flag_reg2
sbrs temp,txc1_bufc
jmp txc1_busy_send
lds temp,flag_reg2
sbr temp,0x01			;txc1_done set
sts flag_reg2,temp
txc1_busy_send:
;-----------------------------
pop temp
out sreg,temp
pop temp
reti

tim2_ovf:
push temp
in temp,sreg
push temp
push temp2
push xh
push xl
;-----------------------------
	ldi temp,tim2_val
	sts tcnt2,temp   ;1.9968 mSec interupt
;-----------------------------
	cbi portb,led_
;-----------------------------
lds temp,ln1_speedc
dec temp
tst temp
brne ovf2_exitl1
lds temp,dsp_speedreg
sbr temp,0x80	;ln1_speedf scroll speed
sts dsp_speedreg,temp
lds temp,ln1_speed
ovf2_exitl1:
sts ln1_speedc,temp
;-----------------------------------------
lds temp,ln2_speedc
dec temp
tst temp
brne ovf2_exitl2
lds temp,dsp_speedreg
sbr temp,0x40	;ln2_speedf scroll speed
sts dsp_speedreg,temp
lds temp,ln2_speed
ovf2_exitl2:
sts ln2_speedc,temp
;-----------------------------------------
/*
lds temp,ln3_speedc
dec temp
tst temp
brne ovf2_exitl3
lds temp,dsp_speedreg
sbr temp,0x20	;ln3_speedf scroll speed
sts dsp_speedreg,temp
lds temp,ln3_speed
ovf2_exitl3:
sts ln3_speedc,temp
;-----------------------------------------
lds temp,ln4_speedc
dec temp
tst temp
brne ovf2_exitl4
lds temp,dsp_speedreg
sbr temp,0x10	;ln4_speedf scroll speed
sts dsp_speedreg,temp
lds temp,ln4_speed
ovf2_exitl4:
sts ln4_speedc,temp
;--------------------------------------
lds temp,ln5_speedc
dec temp
tst temp
brne ovf2_exitl5
lds temp,dsp_speedreg
sbr temp,0x08	;ln5_speedf scroll speed
sts dsp_speedreg,temp
lds temp,ln5_speed
ovf2_exitl5:
sts ln5_speedc,temp
;---------------------------------------
lds temp,ln6_speedc
dec temp
tst temp
brne ovf2_exitl6
lds temp,dsp_speedreg
sbr temp,0x04	;ln6_speedf scroll speed
sts dsp_speedreg,temp
lds temp,ln6_speed
ovf2_exitl6:
sts ln6_speedc,temp
*/
;--------------------------------
lds xl,cnt1
lds xh,cnt1+1
ldi temp,low(465)
ldi temp2,high(465)
adiw x,1
cp xl,temp
cpc xh,temp2
brne ovf2_exit3
lds temp,flag_reg0
sbr temp,0x04			;refresh temp
sts flag_reg0,temp
clr xl
clr xh
ovf2_exit3:
sts cnt1,xl
sts cnt1+1,xh
;---------------------
lds temp,cnt2
inc temp
cpi temp,20
brne ovf2_exit4
lds temp,flag_reg0
sbr temp,0x08			;ln effect speed
sts flag_reg0,temp
clr temp
ovf2_exit4:
sts cnt2,temp
;----------------------------
lds xl,cnt0
lds xh,cnt0+1
ldi temp,low(500)
ldi temp2,high(500)
adiw x,1
cp xl,temp
cpc xh,temp2
brne ovf2_exit
;************************clock_update
clr xl
clr xh
lds temp,flag_reg0
sbr temp,0b00000011		;refresh clock & screen
sts flag_reg0,temp
lds temp,_sec
inc temp
sts _sec,temp
cpi temp,60
brne ovf2_exit
clr temp
sts _sec,temp
lds temp,flag_reg0
sbr temp,0b01100000		;min inc
sts flag_reg0,temp
lds temp,_min
inc temp
sts _min,temp
cpi temp,60
brlo ovf2_exit
clr temp
sts _min,temp
lds temp,_hour
inc temp
sts _hour,temp
cpi temp,24
brlo ovf2_exit
clr temp
sts _hour,temp
ovf2_exit:
sts cnt0,xl
sts cnt0+1,xh
;-------------------------------
pop xl
pop xh
pop temp2
pop temp
out sreg,temp
pop temp
reti

USART0_RXC:
push temp
in temp,sreg
push temp
push zl
push zh
;-------------------------------
	sbi portb,led_
;-------------------------------
lds temp,udr0
sts gps_udr,temp
cpi temp,'$'
brne rx_midle
ldi temp,low(gps_buf)
sts gps_ptrl,temp
ldi temp,high(gps_buf)
sts gps_ptrh,temp
rx_midle:
lds zl,gps_ptrl
lds zh,gps_ptrh
lds temp,gps_udr
st z+,temp
sts gps_ptrl,zl
sts gps_ptrh,zh
cpi temp,'*'
brne rx_exit
ldi temp,low(gps_buf)
sts gps_ptrl,temp
ldi temp,high(gps_buf)
sts gps_ptrh,temp
lds temp,flag_reg2
sbr temp,0x40
sts flag_reg2,temp
rx_exit:
;-------------------------------
pop zh
pop zl
pop temp
out sreg,temp
pop temp
reti

USART1_RXC:
push temp
in temp,sreg
push temp
push zh
push zl
;-------------------------------
	sbi portb,led_
;-------------------------------
lds temp,bluerr_cnt
inc temp
sts bluerr_cnt,temp
cpi temp,226
brlo bluerr_ok
clr temp
sts bluerr_cnt,temp
lds temp,flag_reg1
sbr temp,0x80
sts flag_reg1,temp
ldi temp,low(blu_buf)
sts blu_bufp,temp
ldi temp,high(blu_buf)
sts blu_bufp+1,temp
jmp rx1_exit
bluerr_ok:
lds temp,udr1
lds zl,blu_bufp
lds zh,blu_bufp+1
st z+,temp
sts blu_bufp,zl
sts blu_bufp+1,zh
cpi temp,0x0a
brne rx1_exit
ldi temp,low(blu_buf)
sts blu_bufp,temp
ldi temp,high(blu_buf)
sts blu_bufp+1,temp
lds temp,flag_reg2
sbr temp,0x08
sts flag_reg2,temp
clr temp
sts bluerr_cnt,temp
rx1_exit:
;-------------------------------
pop zl
pop zh
pop temp
out sreg,temp
pop temp
reti

