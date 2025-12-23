con
	_clkmode = 1032
	_xinfreq = 5000000
	max_fixtures = 10
	f_name = 0
	f_channel_address = 16
	f_rgbw_color = 18
	fixture_offset = 22
	fixture_space = 220
pub main
  coginit(0, @entry, 0)
dat
	org	0
entry
	mov	arg01, par wz
 if_ne	jmp	#spininit
	mov	pc, $+2
	call	#LMM_CALL_FROM_COG
	long	@@@_main
cogexit
	cogid	arg01
	cogstop	arg01
spininit
	mov	sp, arg01
	rdlong	objptr, sp
	add	sp, #4
	rdlong	pc, sp
	wrlong	ptr_hubexit_, sp
	add	sp, #4
	rdlong	arg01, sp
	add	sp, #4
	rdlong	arg02, sp
	add	sp, #4
	rdlong	arg03, sp
	add	sp, #4
	rdlong	arg04, sp
	sub	sp, #12
	jmp	#LMM_LOOP
LMM_LOOP
    rdlong LMM_i1, pc
    add    pc, #4
LMM_i1
    nop
    rdlong LMM_i2, pc
    add    pc, #4
LMM_i2
    nop
    rdlong LMM_i3, pc
    add    pc, #4
LMM_i3
    nop
    rdlong LMM_i4, pc
    add    pc, #4
LMM_i4
    nop
    rdlong LMM_i5, pc
    add    pc, #4
LMM_i5
    nop
    rdlong LMM_i6, pc
    add    pc, #4
LMM_i6
    nop
    rdlong LMM_i7, pc
    add    pc, #4
LMM_i7
    nop
    rdlong LMM_i8, pc
    add    pc, #4
LMM_i8
    nop
LMM_jmptop
    jmp    #LMM_LOOP
pc
    long @@@hubentry
lr
    long 0
hubretptr
    long @@@hub_ret_to_cog
LMM_NEW_PC
    long   0
    ' fall through
LMM_CALL
    rdlong LMM_NEW_PC, pc
    add    pc, #4
LMM_CALL_PTR
    wrlong pc, sp
    add    sp, #4
LMM_JUMP_PTR
    mov    pc, LMM_NEW_PC
    jmp    #LMM_LOOP
LMM_JUMP
    rdlong pc, pc
    jmp    #LMM_LOOP
LMM_RET
    sub    sp, #4
    rdlong pc, sp
    jmp    #LMM_LOOP
LMM_CALL_FROM_COG
    wrlong  hubretptr, sp
    add     sp, #4
    jmp  #LMM_LOOP
LMM_CALL_FROM_COG_ret
    ret
    
LMM_CALL_ret
LMM_CALL_PTR_ret
LMM_JUMP_ret
LMM_JUMP_PTR_ret
LMM_RET_ret
LMM_RA
    long	0
    
LMM_FCACHE_LOAD
    rdlong FCOUNT_, pc
    add    pc, #4
    mov    ADDR_, pc
    sub    LMM_ADDR_, pc
    tjz    LMM_ADDR_, #a_fcachegoaddpc
    movd   a_fcacheldlp, #LMM_FCACHE_START
    shr    FCOUNT_, #2
a_fcacheldlp
    rdlong 0-0, pc
    add    pc, #4
    add    a_fcacheldlp,inc_dest1
    djnz   FCOUNT_,#a_fcacheldlp
    '' add in a JMP back out of LMM
    ror    a_fcacheldlp, #9
    movd   a_fcachecopyjmp, a_fcacheldlp
    rol    a_fcacheldlp, #9
a_fcachecopyjmp
    mov    0-0, LMM_jmptop
a_fcachego
    mov    LMM_ADDR_, ADDR_
    jmpret LMM_RETREG,#LMM_FCACHE_START
a_fcachegoaddpc
    add    pc, FCOUNT_
    jmp    #a_fcachego
LMM_FCACHE_LOAD_ret
    ret
inc_dest1
    long (1<<9)
LMM_LEAVE_CODE
    jmp LMM_RETREG
LMM_ADDR_
    long 0
ADDR_
    long 0
FCOUNT_
    long 0
COUNT_
    long 0
prcnt_
    long 0
pushregs_
      movd  :write, #local01
      mov   prcnt_, COUNT_ wz
  if_z jmp  #pushregs_done_
:write
      wrlong 0-0, sp
      add    :write, inc_dest1
      add    sp, #4
      djnz   prcnt_, #:write
pushregs_done_
      wrlong COUNT_, sp
      add    sp, #4
      wrlong fp, sp
      add    sp, #4
      mov    fp, sp
pushregs__ret
      ret
popregs_
      sub   sp, #4
      rdlong fp, sp
      sub   sp, #4
      rdlong COUNT_, sp wz
  if_z jmp  #popregs__ret
      add   COUNT_, #local01
      movd  :read, COUNT_
      sub   COUNT_, #local01
:loop
      sub    :read, inc_dest1
      sub    sp, #4
:read
      rdlong 0-0, sp
      djnz   COUNT_, #:loop
popregs__ret
      ret

multiply_
       mov    itmp2_, muldiva_
       xor    itmp2_, muldivb_
       abs    muldiva_, muldiva_
       abs    muldivb_, muldivb_
	mov    result1, #0
mul_lp_
	shr    muldivb_, #1 wc,wz
 if_c	add    result1, muldiva_
	shl    muldiva_, #1
 if_ne	jmp    #mul_lp_
       shr    itmp2_, #31 wz
 if_nz neg    result1, result1
	mov    muldiva_, result1
multiply__ret
	ret
' code originally from spin interpreter, modified slightly

unsdivide_
       mov     itmp2_,#0
       jmp     #udiv__

divide_
       abs     muldiva_,muldiva_     wc       'abs(x)
       muxc    itmp2_,#%11                    'store sign of x
       abs     muldivb_,muldivb_     wc,wz    'abs(y)
 if_c  xor     itmp2_,#%10                    'store sign of y
 if_z  jmp     #divbyzero__
udiv__
        mov     itmp1_,#0                    'unsigned divide
        mov     DIVCNT,#32
mdiv__
        shr     muldivb_,#1        wc,wz
        rcr     itmp1_,#1
 if_nz   djnz    DIVCNT,#mdiv__
mdiv2__
        cmpsub  muldiva_,itmp1_        wc
        rcl     muldivb_,#1
        shr     itmp1_,#1
        djnz    DIVCNT,#mdiv2__
        test    itmp2_,#1        wc       'restore sign, remainder
        negc    muldiva_,muldiva_ 
        test    itmp2_,#%10      wc       'restore sign, division result
        negc    muldivb_,muldivb_
divbyzero__
divide__ret
unsdivide__ret
	ret
DIVCNT
	long	0

fp
	long	0
imm_1000000000_
	long	1000000000
imm_1000000_
	long	1000000
imm_1056_
	long	1056
imm_115200_
	long	115200
imm_1276_
	long	1276
imm_1280_
	long	1280
imm_2147483648_
	long	-2147483648
imm_250000_
	long	250000
imm_4294967295_
	long	-1
imm_513_
	long	513
imm_541_
	long	541
imm_65532_
	long	65532
itmp1_
	long	0
itmp2_
	long	0
muldiva_
	long	0
muldivb_
	long	0
objptr
	long	@@@objmem
ptr_L__0044_
	long	@@@LR__0038
ptr_L__0047_
	long	@@@LR__0039
ptr_L__0048_
	long	@@@LR__0040
ptr_L__0049_
	long	@@@LR__0041
ptr_L__0050_
	long	@@@LR__0042
ptr_L__0056_
	long	@@@LR__0043
ptr_L__0057_
	long	@@@LR__0044
ptr_L__0058_
	long	@@@LR__0045
ptr_L__0059_
	long	@@@LR__0046
ptr_L__0060_
	long	@@@LR__0047
ptr_L__0061_
	long	@@@LR__0048
ptr_L__0062_
	long	@@@LR__0049
ptr_L__0063_
	long	@@@LR__0050
ptr_L__0064_
	long	@@@LR__0051
ptr_L__0065_
	long	@@@LR__0052
ptr_L__0070_
	long	@@@LR__0053
ptr_L__0071_
	long	@@@LR__0054
ptr__Jz_dmx_driver_dat__
	long	@@@_Jz_dmx_driver_dat_
ptr__Parallax_serial_terminal_dat__
	long	@@@_Parallax_serial_terminal_dat_
ptr__dat__
	long	@@@_dat_
ptr_hubexit_
	long	@@@hubexit
result1
	long	0
sp
	long	@@@stackspace
COG_BSS_START
	fit	496
hub_ret_to_cog
	jmp	#LMM_CALL_FROM_COG_ret
hubentry

_main
	mov	arg01, imm_115200_
	add	objptr, #4
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_start
	add	objptr, #220
	mov	arg01, #1
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_startdmx
	sub	objptr, #220
	mov	arg01, #16
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_char
	mov	arg01, ptr_L__0044_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_charin
	sub	objptr, #4
LR__0001
	mov	arg01, ptr_L__0047_
	add	objptr, #4
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0048_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0049_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0050_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_decin
	mov	_main_dec, result1
	add	objptr, imm_1276_
	mov	main_tmp002_, objptr
	mov	main_tmp003_, #0
	mov	muldiva_, _main_dec
	mov	muldivb_, #22
	sub	objptr, imm_1280_
	call	#multiply_
	mov	arg03, muldiva_
	mov	arg01, main_tmp002_
	mov	arg02, main_tmp003_
	call	#LMM_CALL
	long	@@@__system__bytefill
	mov	_main_k, #0
	mov	_main__limit__0013, _main_dec
	sub	_main__limit__0013, #1
	cmps	_main__limit__0013, #0 wc,wz
 if_a	mov	main_tmp002_, #1
 if_be	neg	main_tmp002_, #1
	mov	_main__step__0014, main_tmp002_
	add	_main__limit__0013, _main__step__0014
LR__0002
	mov	arg01, ptr_L__0056_
	add	objptr, #4
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0057_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr__dat__
	mov	arg02, #15
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_strinmax
	mov	arg01, ptr_L__0058_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_decin
	mov	_main_value, result1
	mov	main_tmp004_, _main_value
	shr	main_tmp004_, #8
	and	main_tmp004_, #255
	mov	main_tmp005_, ptr__dat__
	add	main_tmp005_, #17
	wrbyte	main_tmp004_, main_tmp005_
	and	_main_value, #255
	mov	main_tmp005_, ptr__dat__
	add	main_tmp005_, #18
	wrbyte	_main_value, main_tmp005_
	mov	arg01, ptr_L__0059_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0060_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_hexin
	mov	_main_value, result1
	mov	main_tmp004_, _main_value
	and	main_tmp004_, #255
	mov	main_tmp005_, ptr__dat__
	add	main_tmp005_, #21
	wrbyte	main_tmp004_, main_tmp005_
	mov	main_tmp004_, _main_value
	shr	main_tmp004_, #8
	and	main_tmp004_, #255
	mov	main_tmp005_, ptr__dat__
	add	main_tmp005_, #20
	wrbyte	main_tmp004_, main_tmp005_
	shr	_main_value, #16
	and	_main_value, #255
	mov	main_tmp005_, ptr__dat__
	add	main_tmp005_, #19
	wrbyte	_main_value, main_tmp005_
	mov	arg01, ptr_L__0061_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0062_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, _main_k
	add	arg01, #1
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_dec
	mov	arg01, ptr_L__0063_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr__dat__
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	arg01, ptr_L__0064_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	mov	main_tmp005_, ptr__dat__
	add	main_tmp005_, #17
	rdbyte	_main_value, main_tmp005_
	shl	_main_value, #8
	mov	main_tmp006_, ptr__dat__
	add	main_tmp006_, #18
	rdbyte	main_tmp007_, main_tmp006_
	or	_main_value, main_tmp007_
	mov	arg01, _main_value
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_dec
	mov	arg01, ptr_L__0065_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	sub	objptr, #4
	mov	_main_i, #0
LR__0003
	mov	main_tmp007_, ptr__dat__
	mov	main_tmp006_, #19
	add	main_tmp006_, _main_i
	add	main_tmp006_, main_tmp007_
	rdbyte	arg01, main_tmp006_
	add	objptr, #4
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_dec
	sub	objptr, #4
	cmps	_main_i, #3 wc,wz
 if_ae	add	pc, #4*(LR__0004 - ($+1))
	mov	arg01, ptr_L__0070_
	add	objptr, #4
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	sub	objptr, #4
LR__0004
	mov	arg01, _main_value
	add	arg01, _main_i
	mov	main_tmp009_, ptr__dat__
	mov	main_tmp008_, #19
	add	main_tmp008_, _main_i
	add	main_tmp008_, main_tmp009_
	rdbyte	arg02, main_tmp008_
	add	objptr, #224
	mov	_tmp003_, objptr
	add	_tmp003_, imm_541_
	add	arg01, _tmp003_
	wrbyte	arg02, arg01
	sub	objptr, #224
	add	_main_i, #1
	cmps	_main_i, #4 wc,wz
 if_b	sub	pc, #4*(($+1) - LR__0003)
	add	_main_k, _main__step__0014
	cmp	_main_k, _main__limit__0013 wz
 if_ne	rdlong	pc,pc
	long	@@@LR__0002
	add	objptr, #224
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_putactive
	add	objptr, imm_1056_
	mov	main_tmp002_, objptr
	mov	muldiva_, _main_k
	sub	muldiva_, #1
	mov	muldivb_, #22
	sub	objptr, imm_1280_
	call	#multiply_
	add	main_tmp002_, muldiva_
	mov	arg01, main_tmp002_
	mov	arg02, ptr__dat__
	mov	arg03, #22
	call	#LMM_CALL
	long	@@@__system__bytemove
	mov	arg01, ptr_L__0071_
	add	objptr, #4
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_str
	sub	objptr, #4
	rdlong	pc,pc
	long	@@@LR__0001
_main_ret
	call	#LMM_RET

_Parallax_serial_terminal_start
	mov	COUNT_, #1
	call	#pushregs_
	mov	arg04, arg01
	mov	arg01, #31
	mov	arg02, #30
	mov	arg03, #0
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_startrxtx
	mov	local01, result1
	rdlong	result1, #0
	mov	arg01, result1
	add	arg01, cnt
	waitcnt	arg01, #0
	mov	arg01, #16
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_char
	mov	result1, local01
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_start_ret
	call	#LMM_RET

_Parallax_serial_terminal_startrxtx
	mov	COUNT_, #5
	call	#pushregs_
	mov	local01, arg01
	mov	local02, arg02
	mov	local03, arg03
	mov	local04, arg04
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_stop
	add	objptr, #4
	mov	arg01, objptr
	sub	objptr, #4
	mov	arg02, #0
	mov	arg03, #4
	call	#LMM_CALL
	long	@@@__system__longfill
	add	objptr, #20
	wrlong	local01, objptr
	add	objptr, #4
	wrlong	local02, objptr
	add	objptr, #4
	wrlong	local03, objptr
	sub	objptr, #28
	rdlong	result1, #0
	mov	muldiva_, result1
	mov	muldivb_, local04
	call	#divide_
	add	objptr, #32
	wrlong	muldivb_, objptr
	add	objptr, #8
	mov	local05, objptr
	sub	objptr, #4
	wrlong	local05, objptr
	mov	arg02, ptr__Parallax_serial_terminal_dat__
	sub	objptr, #32
	mov	arg03, objptr
	sub	objptr, #4
	mov	arg01, #30
	call	#LMM_CALL
	long	@@@__system___coginit
	add	result1, #1
	wrlong	result1, objptr
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_startrxtx_ret
	call	#LMM_RET

_Parallax_serial_terminal_stop
	mov	COUNT_, #2
	call	#pushregs_
	rdlong	local01, objptr wz
 if_e	add	pc, #4*(LR__0005 - ($+1))
	rdlong	arg01, objptr
	mov	local02, #0
	wrlong	local02, objptr
	sub	arg01, #1
	cogstop	arg01
	mov	result1, #0
LR__0005
	add	objptr, #4
	mov	arg01, objptr
	sub	objptr, #4
	mov	arg02, #0
	mov	arg03, #9
	call	#LMM_CALL
	long	@@@__system__longfill
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_stop_ret
	call	#LMM_RET

_Parallax_serial_terminal_char
	mov	COUNT_, #3
	call	#pushregs_
	mov	local01, arg01
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0007-@@@LR__0006)
LR__0006
	add	objptr, #12
	rdlong	local02, objptr
	add	local02, #1
	and	local02, #63
	add	objptr, #4
	rdlong	local03, objptr
	sub	objptr, #16
	cmp	local03, local02 wz
 if_e	jmp	#LMM_FCACHE_START + (LR__0006 - LR__0006)
LR__0007
	add	objptr, #12
	rdlong	local02, objptr
	add	objptr, #92
	add	local02, objptr
	wrbyte	local01, local02
	sub	objptr, #92
	rdlong	local02, objptr
	add	local02, #1
	and	local02, #63
	wrlong	local02, objptr
	add	objptr, #16
	rdlong	local02, objptr
	sub	objptr, #28
	test	local02, #8 wz
 if_e	add	pc, #4*(LR__0008 - ($+1))
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_charin
LR__0008
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_char_ret
	call	#LMM_RET

_Parallax_serial_terminal_charin
	mov	COUNT_, #1
	call	#pushregs_
LR__0009
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_rxcheck
	mov	local01, result1
	cmps	local01, #0 wc,wz
 if_b	sub	pc, #4*(($+1) - LR__0009)
	mov	result1, local01
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_charin_ret
	call	#LMM_RET

_Parallax_serial_terminal_str
	mov	COUNT_, #2
	call	#pushregs_
	mov	local01, arg01
	call	#LMM_CALL
	long	@@@__system____builtin_strlen
	mov	local02, result1 wz
 if_e	add	pc, #4*(LR__0011 - ($+1))
LR__0010
	rdbyte	arg01, local01
	add	local01, #1
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_char
	djnz	local02, #LMM_JUMP
	long	@@@LR__0010
LR__0011
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_str_ret
	call	#LMM_RET

_Parallax_serial_terminal_strinmax
	mov	COUNT_, #6
	call	#pushregs_
	mov	local01, arg01
	mov	local02, arg02
LR__0012
	mov	local03, local02 wz
	sub	local02, #1
 if_e	add	pc, #4*(LR__0013 - ($+1))
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_charin
	wrbyte	result1, local01
	rdbyte	local04, local01
	cmp	local04, #13 wz
	add	local01, #1
 if_ne	sub	pc, #4*(($+1) - LR__0012)
LR__0013
	mov	local03, local01
	mov	local05, #0
	sub	local01, #1
	rdbyte	local04, local01
	cmp	local04, #13 wz
 if_e	neg	local05, #1
	add	local03, local05
	mov	local06, #0
	wrbyte	local06, local03
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_strinmax_ret
	call	#LMM_RET

_Parallax_serial_terminal_dec
	mov	COUNT_, #7
	call	#pushregs_
	mov	local01, arg01
	mov	local02, #0
	mov	local03, #0
	cmp	local01, imm_2147483648_ wz
 if_e	neg	local03, #1
	mov	local04, local03
	cmps	local01, #0 wc,wz
 if_ae	add	pc, #4*(LR__0014 - ($+1))
	add	local01, local04
	abs	local01, local01
	mov	arg01, #45
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_char
LR__0014
	mov	local05, imm_1000000000_
	mov	local06, #10
LR__0015
	cmps	local01, local05 wc,wz
 if_b	add	pc, #4*(LR__0016 - ($+1))
	mov	muldiva_, local01
	mov	muldivb_, local05
	call	#divide_
	mov	local03, muldivb_
	add	local03, #48
	mov	local07, #0
	cmp	local05, #1 wz
 if_e	neg	local07, #1
	mov	muldiva_, local04
	mov	muldivb_, local07
	call	#multiply_
	add	local03, muldiva_
	mov	arg01, local03
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_char
	mov	muldiva_, local01
	mov	muldivb_, local05
	call	#divide_
	mov	local01, muldiva_
	neg	local02, #1
	add	pc, #4*(LR__0019 - ($+1))
LR__0016
	cmp	local02, #0 wz
 if_ne	add	pc, #4*(LR__0017 - ($+1))
	cmp	local05, #1 wz
 if_ne	add	pc, #4*(LR__0018 - ($+1))
LR__0017
	mov	arg01, #48
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_char
LR__0018
LR__0019
	mov	muldiva_, local05
	mov	muldivb_, #10
	call	#divide_
	mov	local05, muldivb_
	sub	local06, #1
	mov	local06, local06 wz
 if_ne	sub	pc, #4*(($+1) - LR__0015)
	mov	result1, local02
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_dec_ret
	call	#LMM_RET

_Parallax_serial_terminal_decin
	add	objptr, #168
	mov	arg01, objptr
	sub	objptr, #168
	mov	arg02, #49
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_strinmax
	add	objptr, #168
	mov	arg01, objptr
	sub	objptr, #168
	mov	arg02, #10
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_strtobase
_Parallax_serial_terminal_decin_ret
	call	#LMM_RET

_Parallax_serial_terminal_hexin
	add	objptr, #168
	mov	arg01, objptr
	sub	objptr, #168
	mov	arg02, #49
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_strinmax
	add	objptr, #168
	mov	arg01, objptr
	sub	objptr, #168
	mov	arg02, #16
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_strtobase
_Parallax_serial_terminal_hexin_ret
	call	#LMM_RET

_Parallax_serial_terminal_rxcheck
	neg	_var01, #1
	add	objptr, #8
	rdlong	_var02, objptr
	sub	objptr, #4
	rdlong	_var03, objptr
	sub	objptr, #4
	cmp	_var02, _var03 wz
 if_e	add	pc, #4*(LR__0020 - ($+1))
	add	objptr, #8
	rdlong	_var02, objptr
	add	objptr, #32
	add	_var02, objptr
	rdbyte	_var01, _var02
	sub	objptr, #32
	rdlong	_var02, objptr
	add	_var02, #1
	and	_var02, #63
	wrlong	_var02, objptr
	sub	objptr, #8
LR__0020
	mov	result1, _var01
_Parallax_serial_terminal_rxcheck_ret
	call	#LMM_RET

_Parallax_serial_terminal_strtobase
	mov	_var01, arg01
	mov	_var02, arg02
	mov	_var03, #0
	mov	_var04, #0
LR__0021
	mov	_var05, _var03
	add	_var05, _var01
	rdbyte	_var06, _var05 wz
	add	_var03, #1
 if_e	add	pc, #4*(LR__0022 - ($+1))
	sub	_var06, #1
	mov	_var07, _var06
	and	_var07, #223
	neg	_var08, #15
	add	_var08, _var07
	mov	_var09, #0
	cmps	_var06, #56 wc,wz
 if_a	neg	_var09, #1
	mov	muldiva_, _var09
	mov	muldivb_, #39
	call	#multiply_
	add	_var08, muldiva_
	mov	_var06, _var08
	cmps	_var06, imm_4294967295_ wc,wz
 if_be	sub	pc, #4*(($+1) - LR__0021)
	cmps	_var06, _var02 wc,wz
 if_ae	sub	pc, #4*(($+1) - LR__0021)
	mov	muldiva_, _var04
	mov	muldivb_, _var02
	call	#multiply_
	mov	_var04, muldiva_
	add	_var04, _var06
	sub	pc, #4*(($+1) - LR__0021)
LR__0022
	cmp	_var02, #10 wz
 if_ne	add	pc, #4*(LR__0023 - ($+1))
	rdbyte	_var08, _var01
	cmp	_var08, #45 wz
 if_e	mov	_var08, _var04
 if_e	neg	_var08, _var08
 if_e	mov	_var04, _var08
LR__0023
	mov	result1, _var04
_Parallax_serial_terminal_strtobase_ret
	call	#LMM_RET

_Jz_dmx_driver_startdmx
	mov	COUNT_, #3
	call	#pushregs_
	rdlong	result1, #0
	mov	muldiva_, result1
	mov	muldivb_, imm_250000_
	call	#divide_
	add	objptr, #4
	wrlong	muldivb_, objptr
	sub	objptr, #4
	rdlong	result1, #0
	mov	muldiva_, result1
	mov	muldivb_, imm_1000000_
	call	#divide_
	mov	muldiva_, muldivb_
	mov	muldivb_, #176
	call	#multiply_
	add	objptr, #8
	wrlong	muldiva_, objptr
	sub	objptr, #8
	rdlong	result1, #0
	mov	muldiva_, result1
	mov	muldivb_, imm_1000000_
	call	#divide_
	mov	local01, muldivb_
	shl	local01, #1
	add	local01, muldivb_
	shl	local01, #2
	add	objptr, #12
	wrlong	local01, objptr
	add	objptr, #4
	wrlong	arg01, objptr
	add	objptr, #12
	mov	local02, objptr
	sub	objptr, #8
	wrlong	local02, objptr
	add	objptr, #8
	mov	arg01, objptr
	sub	objptr, #28
	mov	arg02, #0
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytefill
	add	objptr, imm_541_
	mov	arg01, objptr
	sub	objptr, imm_513_
	mov	arg02, objptr
	sub	objptr, #28
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytemove
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_stop
	locknew	result1
	mov	local03, result1
	add	objptr, #24
	wrlong	local03, objptr
	mov	arg02, ptr__Jz_dmx_driver_dat__
	sub	objptr, #20
	mov	arg03, objptr
	sub	objptr, #4
	mov	arg01, #30
	call	#LMM_CALL
	long	@@@__system___coginit
	add	result1, #1
	wrlong	result1, objptr
	mov	sp, fp
	call	#popregs_
_Jz_dmx_driver_startdmx_ret
	call	#LMM_RET

_Jz_dmx_driver_stop
	mov	COUNT_, #2
	call	#pushregs_
	rdlong	local01, objptr wz
 if_e	add	pc, #4*(LR__0024 - ($+1))
	rdlong	arg01, objptr
	mov	local02, #0
	wrlong	local02, objptr
	sub	arg01, #1
	cogstop	arg01
	mov	result1, #0
LR__0024
	mov	sp, fp
	call	#popregs_
_Jz_dmx_driver_stop_ret
	call	#LMM_RET

_Jz_dmx_driver_putactive
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0026-@@@LR__0025)
LR__0025
	add	objptr, #24
	rdlong	arg01, objptr
	sub	objptr, #24
	lockset	arg01 wc
	muxc	result1, imm_4294967295_
	cmp	result1, #0 wz
 if_ne	jmp	#LMM_FCACHE_START + (LR__0025 - LR__0025)
LR__0026
	add	objptr, #28
	mov	arg01, objptr
	add	objptr, imm_513_
	mov	arg02, objptr
	sub	objptr, imm_541_
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytemove
	add	objptr, #24
	rdlong	arg01, objptr
	sub	objptr, #24
	lockclr	arg01 wc
	muxc	result1, imm_4294967295_
_Jz_dmx_driver_putactive_ret
	call	#LMM_RET
hubexit
	jmp	#cogexit

__system___coginit
	and	arg03, imm_65532_
	shl	arg03, #16
	and	arg02, imm_65532_
	shl	arg02, #2
	or	arg03, arg02
	and	arg01, #15
	or	arg03, arg01
	coginit	arg03 wc,wr
 if_b	neg	arg03, #1
	mov	result1, arg03
__system___coginit_ret
	call	#LMM_RET

__system__longfill
	cmp	arg03, #0 wz
 if_e	add	pc, #4*(LR__0029 - ($+1))
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0028-@@@LR__0027)
LR__0027
	wrlong	arg02, arg01
	add	arg01, #4
	djnz	arg03, #LMM_FCACHE_START + (LR__0027 - LR__0027)
LR__0028
LR__0029
__system__longfill_ret
	call	#LMM_RET

__system__bytefill
	cmp	arg03, #0 wz
 if_e	add	pc, #4*(LR__0032 - ($+1))
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0031-@@@LR__0030)
LR__0030
	wrbyte	arg02, arg01
	add	arg01, #1
	djnz	arg03, #LMM_FCACHE_START + (LR__0030 - LR__0030)
LR__0031
LR__0032
__system__bytefill_ret
	call	#LMM_RET

__system__bytemove
	mov	_var01, arg01
	cmp	arg03, #0 wz
 if_e	add	pc, #4*(LR__0035 - ($+1))
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0034-@@@LR__0033)
LR__0033
	rdbyte	_var02, arg02
	wrbyte	_var02, arg01
	add	arg01, #1
	add	arg02, #1
	djnz	arg03, #LMM_FCACHE_START + (LR__0033 - LR__0033)
LR__0034
LR__0035
	mov	result1, _var01
__system__bytemove_ret
	call	#LMM_RET

__system____builtin_strlen
	mov	_var01, #0
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0037-@@@LR__0036)
LR__0036
	rdbyte	_var02, arg01 wz
 if_ne	add	_var01, #1
 if_ne	add	arg01, #1
 if_ne	jmp	#LMM_FCACHE_START + (LR__0036 - LR__0036)
LR__0037
	mov	result1, _var01
__system____builtin_strlen_ret
	call	#LMM_RET

LR__0038
	byte	"Press ENTER to start"
	byte	13
	byte	0
LR__0039
	byte	13
	byte	13
	byte	0
LR__0040
	byte	"+++ DMXdriver +++"
	byte	0
LR__0041
	byte	13
	byte	13
	byte	0
LR__0042
	byte	"How many fixtures would you like to address? 1-10"
	byte	13
	byte	0
LR__0043
	byte	13
	byte	0
LR__0044
	byte	"What name should the fixture get?"
	byte	13
	byte	0
LR__0045
	byte	13
	byte	"address?"
	byte	13
	byte	0
LR__0046
	byte	13
	byte	"choose the color in HEX format?"
	byte	13
	byte	0
LR__0047
	byte	"#"
	byte	0
LR__0048
	byte	13
	byte	13
	byte	0
LR__0049
	byte	"Adding fixture #"
	byte	0
LR__0050
	byte	", "
	byte	0
LR__0051
	byte	13
	byte	"with address: "
	byte	0
LR__0052
	byte	13
	byte	"and RGBW values: "
	byte	0
LR__0053
	byte	","
	byte	0
LR__0054
	byte	13
	byte	0
	long
_dat_
	byte	$20[15]
	byte	$00, $00, $00, $00, $00, $00, $00, $00, $00
	long
_Parallax_serial_terminal_dat_
	byte	$f0, $a9, $bc, $a0, $10, $a8, $fc, $80, $54, $aa, $bc, $08, $01, $b2, $fc, $a0
	byte	$55, $b2, $bc, $2c, $04, $a8, $fc, $80, $54, $aa, $bc, $08, $01, $be, $fc, $a0
	byte	$55, $be, $bc, $2c, $04, $a8, $fc, $80, $54, $ae, $bc, $08, $04, $a8, $fc, $80
	byte	$54, $b0, $bc, $08, $04, $a8, $fc, $80, $54, $b4, $bc, $08, $5a, $c0, $bc, $a0
	byte	$40, $c0, $fc, $80, $04, $ae, $7c, $62, $02, $ae, $7c, $61, $5f, $e8, $9b, $68
	byte	$5f, $ec, $ab, $68, $33, $c8, $fc, $a0, $64, $bc, $bc, $5c, $01, $ae, $7c, $62
	byte	$f2, $b3, $3c, $61, $16, $00, $64, $5c, $09, $b8, $fc, $a0, $58, $ba, $bc, $a0
	byte	$01, $ba, $fc, $28, $f1, $bb, $bc, $80, $58, $ba, $bc, $80, $64, $bc, $bc, $5c
	byte	$5d, $a8, $bc, $a0, $f1, $a9, $bc, $84, $00, $a8, $7c, $c1, $1f, $00, $4c, $5c
	byte	$f2, $b3, $3c, $61, $01, $b6, $fc, $30, $1e, $b8, $fc, $e4, $17, $b6, $fc, $28
	byte	$ff, $b6, $fc, $60, $01, $ae, $7c, $62, $ff, $b6, $d4, $6c, $f0, $ab, $bc, $08
	byte	$5a, $aa, $bc, $80, $55, $b6, $3c, $00, $5a, $aa, $bc, $84, $01, $aa, $fc, $80
	byte	$3f, $aa, $fc, $60, $f0, $ab, $3c, $08, $16, $00, $7c, $5c, $5e, $c8, $bc, $5c
	byte	$f0, $a9, $bc, $a0, $08, $a8, $fc, $80, $54, $aa, $bc, $08, $04, $a8, $fc, $80
	byte	$54, $ac, $bc, $08, $56, $aa, $3c, $86, $33, $00, $68, $5c, $60, $ac, $bc, $80
	byte	$56, $c2, $bc, $00, $60, $ac, $bc, $84, $01, $ac, $fc, $80, $3f, $ac, $fc, $60
	byte	$54, $ac, $3c, $08, $00, $c3, $fc, $68, $02, $c2, $fc, $2c, $01, $c2, $fc, $68
	byte	$0b, $c4, $fc, $a0, $f1, $c7, $bc, $a0, $04, $ae, $7c, $62, $02, $ae, $7c, $61
	byte	$01, $c2, $e0, $6c, $01, $c2, $fc, $29, $5f, $e8, $ab, $70, $5f, $ec, $97, $74
	byte	$58, $c6, $bc, $80, $5e, $c8, $bc, $5c, $63, $a8, $bc, $a0, $f1, $a9, $bc, $84
	byte	$00, $a8, $7c, $c1, $4d, $00, $4c, $5c, $46, $c4, $fc, $e4, $33, $00, $7c, $5c
	long
_Jz_dmx_driver_dat_
	byte	$f0, $6f, $bc, $a0, $37, $74, $bc, $08, $04, $6e, $fc, $80, $37, $76, $bc, $08
	byte	$04, $6e, $fc, $80, $37, $78, $bc, $08, $04, $6e, $fc, $80, $37, $70, $bc, $08
	byte	$01, $86, $fc, $a0, $38, $86, $bc, $2c, $04, $6e, $fc, $80, $37, $7a, $bc, $08
	byte	$04, $6e, $fc, $80, $37, $7c, $bc, $08, $43, $e8, $bf, $68, $43, $ec, $bf, $68
	byte	$43, $e8, $bf, $64, $f1, $81, $bc, $a0, $3b, $80, $bc, $80, $00, $80, $fc, $f8
	byte	$43, $e8, $bf, $68, $f1, $81, $bc, $a0, $3c, $80, $bc, $80, $00, $80, $fc, $f8
	byte	$00, $7e, $fc, $a0, $3d, $6e, $bc, $a0, $01, $7e, $fc, $80, $06, $7c, $7c, $0e
	byte	$1b, $00, $54, $5c, $3d, $84, $bc, $00, $07, $7c, $7c, $0c, $01, $7a, $fc, $80
	byte	$03, $72, $fc, $a0, $08, $72, $fc, $2c, $39, $84, $bc, $68, $02, $84, $fc, $2c
	byte	$01, $84, $fc, $68, $0c, $82, $fc, $a0, $f1, $81, $bc, $a0, $01, $84, $fc, $29
	byte	$43, $e8, $bf, $70, $3a, $80, $bc, $80, $00, $80, $fc, $f8, $27, $82, $fc, $e4
	byte	$01, $72, $fc, $a0, $09, $72, $fc, $2c, $3f, $72, $3c, $85, $1a, $00, $4c, $5c
	byte	$37, $7a, $bc, $a0, $43, $e8, $bf, $68, $f1, $81, $bc, $a0, $40, $70, $bc, $a0
	byte	$3c, $70, $bc, $80, $00, $70, $fc, $f8, $10, $00, $7c, $5c
objmem
	long	0[375]
stackspace
	long	0[1]
	org	COG_BSS_START
_main__limit__0013
	res	1
_main__step__0014
	res	1
_main_dec
	res	1
_main_i
	res	1
_main_k
	res	1
_main_value
	res	1
_tmp003_
	res	1
_var01
	res	1
_var02
	res	1
_var03
	res	1
_var04
	res	1
_var05
	res	1
_var06
	res	1
_var07
	res	1
_var08
	res	1
_var09
	res	1
arg01
	res	1
arg02
	res	1
arg03
	res	1
arg04
	res	1
local01
	res	1
local02
	res	1
local03
	res	1
local04
	res	1
local05
	res	1
local06
	res	1
local07
	res	1
main_tmp002_
	res	1
main_tmp003_
	res	1
main_tmp004_
	res	1
main_tmp005_
	res	1
main_tmp006_
	res	1
main_tmp007_
	res	1
main_tmp008_
	res	1
main_tmp009_
	res	1
LMM_RETREG
	res	1
LMM_FCACHE_START
	res	97
LMM_FCACHE_END
	fit	496
