/*
 * lcd_strings.inc
 *
 *  Created: 26.06.2019 14:51:52
 *   Author: janos
 */ 

; Month offset table for day-of-week calculation (Mar=0, Apr=1, ..., Jan=10, Feb=11)
month_offset_table:
.db 2, 5, 0, 3, 5, 1, 4, 6, 2, 4, 0, 3
table_ver1:
.db "LED",0XFF
table_ver2:
.db " Display",0XFF
table_ver3:
.db "  +40749476260",0XFF
table_ver4:
.db "    128x48-p",0XFF
table_200err:
.db "E200! check max char count/line",0XFF
table_err200blu:
.db 0X0D,0X0A,"-ERROR-200!",0X0D,0X0A,"-please check:",0X0D,0X0A,"-max char count reached !",0X0D,0X0A,"-enable <CR> + <LF> cmd ending !",0X0D,0X0A,"janos.szabo@gmail.com +40749476260",0X0D,0X0A,0x0ff
table_201err:
.db "E201! check min char count/line",0XFF
table_err201blu:
.db 0X0D,0X0A,"-ERROR-201!",0X0D,0X0A,"-please check:",0X0D,0X0A,"-min char count/line !",0X0D,0X0A,"-enable <CR> + <LF> cmd ending !",0X0D,0X0A,"janos.szabo@gmail.com +40749476260",0X0D,0X0A,0x0ff
table_bluver:
.db "LED Display 64x16p",0X0D,0X0A,"VERSION: 1.9.1-2027|max char count = 200/line",0X0D,0X0A,"CPU: ATMega1284P @ 20Mhz",0X0D,0X0A,"janos.szabo@gmail.com +40749476260",0X0D,0X0A,0x0ff
table_blucmderr:
.db "-cmd ERROR !",0X0D,0X0A,0xff
table_blureset:
.db "-reseting device !",0X0D,0X0A,"-please wait...",0X0D,0X0A,0xff
table_bluok:
.db "-OK !",0X0D,0X0A,0xff
table_bluthnx:
.db "-Thank You !",0X0D,0X0A,0xff
table_blupsw:
.db "-INVALID PASSWORD !",0X0D,0X0A,"-please contact:+40749476260",0X0D,0X0A,"           janos.szabo@gmail.com",0X0D,0X0A,0xff
table_blunpsw:
.db "-DEMO VERSION !",0X0D,0X0A,"-please contact:+40749476260",0X0D,0X0A,"           janos.szabo@gmail.com",0X0D,0X0A,0xff
table_ln1txt_prg0:
.db "    DEMO version please contact:+40749476260;janos.szabo@gmail.com    ",0xff
table_ln1txt_lma:
.db "    La Multi Ani!    ",0xff
table_ln1txt_cra:
.db "    Craciun Fericit!    ",0xff
/*
table_tout:
.db "out:",0x00  
table_tagt:
.db "agt:",0x00 
table_tret:
.db "ret:",0x00 
table_tliv:
.db "liv:",0x00
table_traul:
.db "raul:",0x00
table_treni:
.db "reni:",0x00
table_time:
.db "--:--",0x00
table_date:
.db "--/--",0x00
table_s1rom:
.db 0x28,0xC7,0xEC,0xB7,0x09,0x00,0x00,0x66 ;living TEMP
table_s2rom:
.db 0x28,0XD2,0X69,0XB8,0X09,0X00,0X00,0X55
table_s3rom:
.db 0x28,0XD4,0XF3,0XB7,0X09,0X00,0X00,0X77
table_s4rom:
.db 0x28,0X0F,0X70,0XB8,0X09,0X00,0X00,0X54
table_s5rom:
.db 0x28,0X7F,0X76,0XB8,0X09,0X00,0X00,0X50 ;agt  temp
table_s6rom:
.db 0x28,0X73,0XDE,0XB2,0X09,0X00,0X00,0X3B ;out temp
table_s7rom:
.db 0x28,0XD4,0XF9,0XB7,0X09,0X00,0X00,0XCA ;RETUR temp
table_sxrom:
.db 0x28,0XE6,0XB4,0XB7,0X09,0X00,0X00,0X4C
*/