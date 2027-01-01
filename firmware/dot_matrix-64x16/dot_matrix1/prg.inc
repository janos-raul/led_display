/*
 * prg.inc
 *
 *  Created: 04/12/24 8:00:21 PM
 *   Author: janos
 */ 

pc1_exe:
call txc1_busy
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
ldi temp,'P'
st y+,temp
ldi temp,'1'
st y+,temp
ldi temp,' '
st y+,temp

ldi xh,high(table_p1)
ldi xl,low(table_p1)
call eeprom_read
st y+,temp

ldi temp,' '
st y+,temp

adiw x,1
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp

ldi xh,high(table_p1)
ldi xl,low(table_p1)
adiw x,2
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp
ldi temp,':'
st y+,temp
ldi temp,' '
st y+,temp
ldi temp,'|'
st y+,temp

ldi xh,high(p1_txt)
ldi xl,low(p1_txt)
pc1_xcpy:
ld temp,x+
st y+,temp
cpi temp,0xff
brne pc1_xcpy
sbiw y,1
ldi temp,'|'
st y+,temp
ldi temp,0x0d
st y+,temp
ldi temp,0x0a
st y+,temp
ldi temp,0xff
st y,temp
call tx1_send_buf
ret

tx1_send_buf:
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
ld temp,y+
sts blutx1_ptr,yl
sts blutx1_ptr+1,yh
sts udr1,temp
ldi temp,0b11111000
sts ucsr1b,temp
lds temp,flag_reg2
cbr temp,0x03
sts flag_reg2,temp
ret

txc1_busy:
lds temp,flag_reg2
sbrs temp,txc1_bufc
jmp txc1_busy
txc1_busyc:
lds temp,flag_reg2
sbrs temp,txc1_done
jmp txc1_busyc
ret

pc2_exe:
call txc1_busy
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
ldi temp,'P'
st y+,temp
ldi temp,'2'
st y+,temp
ldi temp,' '
st y+,temp

ldi xh,high(table_p2)
ldi xl,low(table_p2)
call eeprom_read
st y+,temp

ldi temp,' '
st y+,temp

adiw x,1
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp

ldi xh,high(table_p2)
ldi xl,low(table_p2)
adiw x,2
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp
ldi temp,':'
st y+,temp
ldi temp,' '
st y+,temp
ldi temp,'|'
st y+,temp

ldi xh,high(p2_txt)
ldi xl,low(p2_txt)
pc2_xcpy:
ld temp,x+
st y+,temp
cpi temp,0xff
brne pc2_xcpy
sbiw y,1
ldi temp,'|'
st y+,temp
ldi temp,0x0d
st y+,temp
ldi temp,0x0a
st y+,temp
ldi temp,0xff
st y,temp
call tx1_send_buf
ret

pc3_exe:
call txc1_busy
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
ldi temp,'P'
st y+,temp
ldi temp,'3'
st y+,temp
ldi temp,' '
st y+,temp

ldi xh,high(table_p3)
ldi xl,low(table_p3)
call eeprom_read
st y+,temp

ldi temp,' '
st y+,temp

adiw x,1
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp

ldi xh,high(table_p3)
ldi xl,low(table_p3)
adiw x,2
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp
ldi temp,':'
st y+,temp
ldi temp,' '
st y+,temp
ldi temp,'|'
st y+,temp

ldi xh,high(p3_txt)
ldi xl,low(p3_txt)
pc3_xcpy:
ld temp,x+
st y+,temp
cpi temp,0xff
brne pc3_xcpy
sbiw y,1
ldi temp,'|'
st y+,temp
ldi temp,0x0d
st y+,temp
ldi temp,0x0a
st y+,temp
ldi temp,0xff
st y,temp
call tx1_send_buf
ret

pc4_exe:
call txc1_busy
ldi yh,high(blutx1_buf)
ldi yl,low(blutx1_buf)
ldi temp,'P'
st y+,temp
ldi temp,'4'
st y+,temp
ldi temp,' '
st y+,temp

ldi xh,high(table_p4)
ldi xl,low(table_p4)
call eeprom_read
st y+,temp

ldi temp,' '
st y+,temp

adiw x,1
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp

ldi xh,high(table_p4)
ldi xl,low(table_p4)
adiw x,2
call eeprom_read
clr fbin1
clr fbin2
mov fbin0,temp
call bin3bcd
mov temp,tbcd0
swap temp
andi temp,0x0f
ori temp,0x30
st y+,temp
mov temp,tbcd0
andi temp,0x0f
ori temp,0x30
st y+,temp

ldi temp,' '
st y+,temp
ldi temp,':'
st y+,temp
ldi temp,' '
st y+,temp
ldi temp,'|'
st y+,temp

ldi xh,high(p4_txt)
ldi xl,low(p4_txt)
pc4_xcpy:
ld temp,x+
st y+,temp
cpi temp,0xff
brne pc4_xcpy
sbiw y,1
ldi temp,'|'
st y+,temp
ldi temp,0x0d
st y+,temp
ldi temp,0x0a
st y+,temp
ldi temp,0xff
st y,temp
call tx1_send_buf
ret

p1_exe:
ld temp,z
cpi temp,'D'
brne p1_not_dis
jmp p1_disabled
p1_not_dis:
cpi temp,'E'
breq p1_enabled
jmp no_string_exe

p1_enabled:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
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
brlo speedp1d_ok
call send_erbl
ret
speedp1d_ok:
cpi temp,1
brsh speedp11d_ok
call send_erbl
ret
speedp11d_ok:
ldi xh,high(table_p1)
ldi xl,low(table_p1)
adiw x,1
call eeprom_write
sts p1_cntd,temp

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
brlo speedp1s_ok
call send_erbl
ret
speedp1s_ok:
cpi temp,1
brsh speedp11s_ok
call send_erbl
ret
speedp11s_ok:
ldi xh,high(table_p1)
ldi xl,low(table_p1)
adiw x,2
call eeprom_write
sts p1_spd,temp

ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_p1txt)
ldi xl,low(table_p1txt)
ldi zh,high(p1_txt)
ldi zl,low(p1_txt)
clr temp2
write_eep1:
ld temp,y+
cpi temp,0xe2
brne skip5p1
adiw y,5
;subi temp2,-5
skip5p1:
cpi temp,0x3f
brne skip2p1
ld temp3,y
cpi temp3,0x3f
brne skip2p1
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2p1:
st z+,temp
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
brsh p1_bufovf
cpi temp,0x0d
brne write_eep1
cpi temp2,1
breq p1_bufund
p1_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
st -z,temp
lds temp2,flag_reg1
sbr temp2,0x40
sts flag_reg1,temp2
ldi xh,high(table_p1)
ldi xl,low(table_p1)
ldi temp,'E'
call eeprom_write
call send_okbl
call pc1_exe
ret
p1_bufund:
call send_err201bl

p1_disabled:
call send_okbl
ldi xh,high(table_p1)
ldi xl,low(table_p1)
ldi temp,'D'
call eeprom_write
lds temp2,flag_reg1
cbr temp2,0x40
sts flag_reg1,temp2
ret

p2_exe:
ld temp,z
cpi temp,'D'
brne p2_not_dis
jmp p2_disabled
p2_not_dis:
cpi temp,'E'
breq p2_enabled
jmp no_string_exe

p2_enabled:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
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
brlo speedp2d_ok
call send_erbl
ret
speedp2d_ok:
cpi temp,1
brsh speedp22d_ok
call send_erbl
ret
speedp22d_ok:
ldi xh,high(table_p2)
ldi xl,low(table_p2)
adiw x,1
call eeprom_write
sts p2_cntd,temp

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
brlo speedp2s_ok
call send_erbl
ret
speedp2s_ok:
cpi temp,1
brsh speedp22s_ok
call send_erbl
ret
speedp22s_ok:
ldi xh,high(table_p2)
ldi xl,low(table_p2)
adiw x,2
call eeprom_write
sts p2_spd,temp

ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_p2txt)
ldi xl,low(table_p2txt)
ldi zh,high(p2_txt)
ldi zl,low(p2_txt)
clr temp2
write_eep2:
ld temp,y+
cpi temp,0xe2
brne skip5p2
adiw y,5
;subi temp2,-5
skip5p2:
cpi temp,0x3f
brne skip2p2
ld temp3,y
cpi temp3,0x3f
brne skip2p2
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2p2:
st z+,temp
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq p2_bufovf
cpi temp,0x0d
brne write_eep2
cpi temp2,1
breq p2_bufund
p2_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
st -z,temp
lds temp2,flag_reg1
sbr temp2,0x20
sts flag_reg1,temp2
ldi xh,high(table_p2)
ldi xl,low(table_p2)
ldi temp,'E'
call eeprom_write
call send_okbl
call pc2_exe
ret
p2_bufund:
call send_err201bl

p2_disabled:
call send_okbl
ldi xh,high(table_p2)
ldi xl,low(table_p2)
ldi temp,'D'
call eeprom_write
lds temp2,flag_reg1
cbr temp2,0x20
sts flag_reg1,temp2
ret

p3_exe:
ld temp,z
cpi temp,'D'
brne p3_not_dis
jmp p3_disabled
p3_not_dis:
cpi temp,'E'
breq p3_enabled
jmp no_string_exe

p3_enabled:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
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
brlo speedp3d_ok
call send_erbl
ret
speedp3d_ok:
cpi temp,1
brsh speedp33d_ok
call send_erbl
ret
speedp33d_ok:
ldi xh,high(table_p3)
ldi xl,low(table_p3)
adiw x,1
call eeprom_write
sts p3_cntd,temp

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
brlo speedp3s_ok
call send_erbl
ret
speedp3s_ok:
cpi temp,1
brsh speedp33s_ok
call send_erbl
ret
speedp33s_ok:
ldi xh,high(table_p3)
ldi xl,low(table_p3)
adiw x,2
call eeprom_write
sts p3_spd,temp

ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_p3txt)
ldi xl,low(table_p3txt)
ldi zh,high(p3_txt)
ldi zl,low(p3_txt)
clr temp2
write_eep3:
ld temp,y+
cpi temp,0xe2
brne skip5p3
adiw y,5
;subi temp2,-5
skip5p3:
cpi temp,0x3f
brne skip2p3
ld temp3,y
cpi temp3,0x3f
brne skip2p3
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2p3:
st z+,temp
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq p3_bufovf
cpi temp,0x0d
brne write_eep3
cpi temp2,1
breq p3_bufund
p3_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
st -z,temp
lds temp2,flag_reg1
sbr temp2,0x10
sts flag_reg1,temp2
ldi xh,high(table_p3)
ldi xl,low(table_p3)
ldi temp,'E'
call eeprom_write
call send_okbl
call pc3_exe
ret
p3_bufund:
call send_err201bl

p3_disabled:
call send_okbl
ldi xh,high(table_p3)
ldi xl,low(table_p3)
ldi temp,'D'
call eeprom_write
lds temp2,flag_reg1
cbr temp2,0x10
sts flag_reg1,temp2
ret

p4_exe:
ld temp,z
cpi temp,'D'
brne p4_not_dis
jmp p4_disabled
p4_not_dis:
cpi temp,'E'
breq p4_enabled
jmp no_string_exe

p4_enabled:
ldi zl,low(blu_buf+4)
ldi zh,high(blu_buf+4)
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
brlo speedp4d_ok
call send_erbl
ret
speedp4d_ok:
cpi temp,1
brsh speedp44d_ok
call send_erbl
ret
speedp44d_ok:
ldi xh,high(table_p4)
ldi xl,low(table_p4)
adiw x,1
call eeprom_write
sts p4_cntd,temp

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
brlo speedp4s_ok
call send_erbl
ret
speedp4s_ok:
cpi temp,1
brsh speedp44s_ok
call send_erbl
ret
speedp44s_ok:
ldi xh,high(table_p4)
ldi xl,low(table_p4)
adiw x,2
call eeprom_write
sts p4_spd,temp

ldi yl,low(blu_buf+10)
ldi yh,high(blu_buf+10)
ldi xh,high(table_p4txt)
ldi xl,low(table_p4txt)
ldi zh,high(p4_txt)
ldi zl,low(p4_txt)
clr temp2
write_eep4:
ld temp,y+
cpi temp,0xe2
brne skip5p4
adiw y,5
;subi temp2,-5
skip5p4:
cpi temp,0x3f
brne skip2p4
ld temp3,y
cpi temp3,0x3f
brne skip2p4
ldi temp,0xe3
adiw y,1
;subi temp2,-2
skip2p4:
st z+,temp
call eeprom_write
adiw x,1
inc temp2
cpi temp2,201
breq p4_bufovf
cpi temp,0x0d
brne write_eep4
cpi temp2,1
breq p4_bufund
p4_bufovf:
sbiw x,1
ldi temp,0xff
call eeprom_write
st -z,temp
lds temp2,flag_reg1
sbr temp2,0x08
sts flag_reg1,temp2
ldi xh,high(table_p4)
ldi xl,low(table_p4)
ldi temp,'E'
call eeprom_write
call send_okbl
call pc4_exe
ret
p4_bufund:
call send_err201bl

p4_disabled:
call send_okbl
ldi xh,high(table_p4)
ldi xl,low(table_p4)
ldi temp,'D'
call eeprom_write
lds temp2,flag_reg1
cbr temp2,0x08
sts flag_reg1,temp2
ret
