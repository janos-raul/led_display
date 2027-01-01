/*
 * reg_def.inc
 *
 *  Created: 26.06.2019 11:45:57
 *   Author: janos
 */ 
.def	fbin0	=r16	; binary value byte 0 (LSB)
.def	fbin1	=r17	; binary value byte 1
.def	fbin2	=r18	; binary value byte 2 (MSB)
.def	tBCD0	=r20	; BCD value digits 0 and 1
.def	tBCD1	=r21	; BCD value digits 2 and 3
.def	tBCD2	=r22	; BCD value digits 4 and 5
.def	tBCD3	=r23	; BCD value digits 6 and 7 (MSD)
.def	fBCD0	=r16	; BCD value digits 0 and 1
.def	fBCD1	=r17	; BCD value digits 2 and 3
.def	fBCD2	=r18	; BCD value digits 4 and 5
.def	fBCD3	=r19	; BCD value digits 6 and 7 (MSD is 0|1)
.def	tbin0	=r20	; binary value byte 0 (LSB)
.def	tbin1	=r21	; binary value byte 1
.def	tbin2	=r22	; binary value byte 2 (MSB)

.equ PAGESIZEB = PAGESIZE*2

; unlock code for the "psw" command, 4 characters
; placeholder: set your own before building, never commit the real one
.equ PSW_1 = '0'
.equ PSW_2 = '0'
.equ PSW_3 = '0'
.equ PSW_4 = '0'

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

.equ DO_			= pa0 
.equ CLK_			= pa1
.equ CS_1			= pa3
.equ CS_2			= pa5 
.equ CS_3			= pb2
.equ CS_4			= pc6
.equ CS_5			= pc3
.equ CS_6			= pc1

.equ led_			= pb5
.equ one_wire		= pb0

.equ tim2_val = 0xd9	;1.9968 mSec
/*
;****flags reg_free
.equ free7			= 7 ;0x80
.equ free6			= 6 ;0x40
.equ free5			= 5 ;0x20
.equ free4	 		= 4 ;0x10
.equ free3		 	= 3 ;0x08
.equ free2		 	= 2 ;0x04
.equ free1			= 1 ;0x02
.equ free0			= 0 ;0x01 
*/

;****flags reg0
.equ demo_f			= 7 ;0x80
.equ min_p			= 6 ;0x40
.equ min_f			= 5 ;0x20
.equ ln_eff 		= 4 ;0x10
.equ ln_efspeed 	= 3 ;0x08
.equ refresh_temp 	= 2 ;0x04
.equ sec_f			= 1 ;0x02
.equ refresh_scr	= 0 ;0x01 

;****flags reg1
.equ bluerr_int		= 7 ;0x80
.equ p1_int			= 6 ;0x40
.equ p2_int			= 5 ;0x20
.equ p3_int			= 4 ;0x10
.equ p4_int			= 3 ;0x08
.equ demo_p			= 2 ;0x04
.equ lma_int		= 1 ;0x02
.equ cra_int		= 0 ;0x01

;****flags reg2
.equ blu_err			= 7 ;0x80
.equ gps_rx				= 6 ;0x40
.equ x_int				= 5 ;0x20
.equ cnt_f				= 4 ;0x10
.equ blu_rx		 		= 3 ;0x08
.equ got_tim			= 2 ;0x04
.equ txc1_bufc			= 1 ;0x02
.equ txc1_done			= 0 ;0x01

;****flags reg3
.equ xble_flag			= 7 ;0x80
.equ xgps_rx			= 6 ;0x40
.equ xx_int				= 5 ;0x20
.equ xcnt_f				= 4 ;0x10
.equ xblu_rx			= 3 ;0x08
.equ xgot_tim			= 2 ;0x04
.equ xtxc1_bufc			= 1 ;0x02
.equ xtxc1_done			= 0 ;0x01

;****flags reg_4
.equ sumt_done		= 7 ;0x80
.equ wint_done		= 6 ;0x40
.equ free5			= 5 ;0x20
.equ free4	 		= 4 ;0x10
.equ free3		 	= 3 ;0x08
.equ free2		 	= 2 ;0x04
.equ free1			= 1 ;0x02
.equ free0			= 0 ;0x01

;****dsp_speedreg  sram
.equ ln1_speedf				= 7 ;0x80
.equ ln2_speedf				= 6 ;0x40
.equ ln3_speedf				= 5 ;0x20
.equ ln4_speedf    			= 4 ;0x10
.equ ln5_speedf		 		= 3 ;0x08
.equ ln6_speedf				= 2 ;0x04
;.equ lnd_sena333			= 1 ;0x02
;.equ lnd_tena333			= 0 ;0x01

;****dsp_effreg  sram+eeprom
.equ ln1_eff				= 7 ;0x80
.equ ln2_eff				= 6 ;0x40
.equ ln3_eff				= 5 ;0x20
.equ ln4_eff    			= 4 ;0x10
.equ ln5_eff		 		= 3 ;0x08
.equ ln6_eff				= 2 ;0x04
;.equ lnd_sena333			= 1 ;0x02
;.equ lnd_tena333			= 0 ;0x01

;****dsp_16reg  sram
.equ lnu_chrf 				= 7 ;0x80 
.equ lnm_chrf				= 6 ;0x40 
.equ lnd_chrf				= 5 ;0x20
.equ lnbu_chrf				= 4 ;0x10
.equ lnbd_chrf				= 3 ;0x08
;.equ un_used0				= 2 ;0x04
;.equ un_used1				= 1 ;0x02
;.equ un_used2				= 0 ;0x01

;****dsp_8reg  sram
.equ ln1_strf 				= 7 ;0x80 
.equ ln2_strf				= 6 ;0x40 
.equ ln3_strf				= 5 ;0x20
.equ ln4_strf				= 4 ;0x10
.equ ln5_strf				= 3 ;0x08
.equ ln6_strf				= 2 ;0x04
;.equ un_used4				= 1 ;0x02
;.equ un_used5				= 0 ;0x01

;****dsp_invreg  sram+eeprom
.equ ln1_if 			= 7 ;0x80 
.equ ln2_if				= 6 ;0x40 
.equ ln3_if				= 5 ;0x20
.equ ln4_if				= 4 ;0x10
.equ ln5_if				= 3 ;0x08
.equ ln6_if				= 2 ;0x04
;.equ ln3_oi			= 1 ;0x02
.equ logo_i				= 0 ;0x01

;****dsp_s8reg  sram+eeprom
.equ ln1_sena				= 7 ;0x80 
.equ ln2_sena				= 6 ;0x40 
.equ ln3_sena				= 5 ;0x20
.equ ln4_sena				= 4 ;0x10
.equ ln5_sena				= 3 ;0x08
.equ ln6_sena				= 2 ;0x04
;.equ ln4_senamm			= 1 ;0x02
;.equ ln4_tenamm			= 0 ;0x01
;****dsp_s8regr  sram+eeprom
.equ ln1_rsena				= 7 ;0x80 
.equ ln2_rsena				= 6 ;0x40 
.equ ln3_rsena				= 5 ;0x20
.equ ln4_rsena				= 4 ;0x10
.equ ln5_rsena				= 3 ;0x08
.equ ln6_rsena				= 2 ;0x04
;.equ ln4_senamm			= 1 ;0x02
;.equ ln4_tenamm			= 0 ;0x01
;****dsp_t8reg  sram+eeprom
.equ ln1_tena				= 7 ;0x80 
.equ ln2_tena				= 6 ;0x40 
.equ ln3_tena				= 5 ;0x20
.equ ln4_tena				= 4 ;0x10
.equ ln5_tena				= 3 ;0x08
.equ ln6_tena				= 2 ;0x04
;.equ ln4_senaxx			= 1 ;0x02
;.equ ln4_tenaxx			= 0 ;0x01
;****dsp_st16reg0  sram+eeprom
.equ lnu_sena				= 7 ;0x80 
.equ lnm_sena				= 6 ;0x40 
.equ lnd_sena				= 5 ;0x20
.equ lnu_tena				= 4 ;0x10
.equ lnm_tena				= 3 ;0x08
.equ lnd_tena				= 2 ;0x04
.equ lnbu_sena				= 1 ;0x02
.equ lnbd_sena				= 0 ;0x01
;****dsp_st16reg1  sram+eeprom
.equ lnbu_tena				= 7 ;0x80 
.equ lnbd_tena				= 6 ;0x40 
.equ lnu_rsena				= 5 ;0x20
.equ lnm_rsena				= 4 ;0x10
.equ lnd_rsena				= 3 ;0x08
.equ lnbu_rsena				= 2 ;0x04
.equ lnbd_rsena				= 1 ;0x02
;.equ lng_tenaxx2			= 0 ;0x01
;****dsp_st16reg2  sram+eeprom
.equ lng_sena				= 7 ;0x80 
.equ lng_rsena				= 6 ;0x40 
;.equ lnu_rsena				= 5 ;0x20
;.equ lnm_rsena				= 4 ;0x10
;.equ lnd_rsena				= 3 ;0x08
;.equ lnbu_rsena			= 2 ;0x04
;.equ lnbd_rsena			= 1 ;0x02
;.equ ln4_tenaxx2			= 0 ;0x01
;****dsp_datereg sram+eeprom
.equ ln1_d					= 7 ;0x80 
.equ ln2_d					= 6 ;0x40
.equ ln3_d					= 5 ;0x20
.equ ln4_d		   			= 4 ;0x10
.equ ln5_d			 		= 3 ;0x08
.equ ln6_d					= 2 ;0x04
;.equ lnxxx1				= 1 ;0x02
;.equ lnxxx					= 0 ;0x01
;****dsp_tempreg  sram+eeprom
.equ ln1_t					= 7 ;0x80
.equ ln2_t					= 6 ;0x40
.equ ln3_t					= 5 ;0x20
.equ ln4_t		   			= 4 ;0x10
.equ ln5_t			 		= 3 ;0x08
.equ ln6_t					= 2 ;0x04
;.equ lnx12					= 1 ;0x02
;.equ lnx23					= 0 ;0x01
;****dsp_clkreg  sram+eeprom
.equ ln1_c					= 7 ;0x80 
.equ ln2_c					= 6 ;0x40 
.equ ln3_c					= 5 ;0x20
.equ ln4_c					= 4 ;0x10
.equ ln5_c					= 3 ;0x08
.equ ln6_c					= 2 ;0x04
;.equ ln3_ov				= 1 ;0x02
;.equ ln4_ov				= 0 ;0x01

.def	t0=	r4
.def	t1=	r5
.def	t2=	r6
.def	t3=	r7
.def	t4=	r8
.def	t5=	r9
.def	t6=	r26
.def	t7=	r27
.def   cnt= r31

.def	a0=	r18 ;a  axb=a(rez)
.def	a1=	r19 ;a  a:b=a(rez)
.def	a2=	r20
.def	a3=	r21
.def	a4=	r22
.def	a5=	r23
.def	a6=	r24
.def	a7=	r25

.def	b0=	r10 ;b
.def	b1=	r11
.def	b2=	r12
.def	b3=	r13
.def	b4=	r14
.def	b5=	r15
.def	b6=	r16
.def	b7=	r17