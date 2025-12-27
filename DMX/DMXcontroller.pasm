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
imm_1000000_
	long	1000000
imm_1026_
	long	1026
imm_1034_
	long	1034
imm_1038_
	long	1038
imm_115200_
	long	115200
imm_1282_
	long	1282
imm_250000_
	long	250000
imm_4294967295_
	long	-1
imm_513_
	long	513
imm_65532_
	long	65532
imm_769_
	long	769
itmp1_
	long	0
itmp2_
	long	0
objptr
	long	@@@objmem
ptr__Jz_dmx_driver_dat__
	long	@@@_Jz_dmx_driver_dat_
ptr__Parallax_serial_terminal_dat__
	long	@@@_Parallax_serial_terminal_dat_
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
	add	objptr, #224
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_start
	sub	objptr, #224
LR__0001
	add	objptr, #224
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_putreceive
	sub	objptr, #224
	sub	pc, #4*(($+1) - LR__0001)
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
 if_e	add	pc, #4*(LR__0002 - ($+1))
	rdlong	arg01, objptr
	mov	local02, #0
	wrlong	local02, objptr
	sub	arg01, #1
	cogstop	arg01
	mov	result1, #0
LR__0002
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
	long	(@@@LR__0004-@@@LR__0003)
LR__0003
	add	objptr, #12
	rdlong	local02, objptr
	add	local02, #1
	and	local02, #63
	add	objptr, #4
	rdlong	local03, objptr
	sub	objptr, #16
	cmp	local03, local02 wz
 if_e	jmp	#LMM_FCACHE_START + (LR__0003 - LR__0003)
LR__0004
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
 if_e	add	pc, #4*(LR__0005 - ($+1))
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_charin
LR__0005
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_char_ret
	call	#LMM_RET

_Parallax_serial_terminal_charin
	mov	COUNT_, #1
	call	#pushregs_
LR__0006
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_rxcheck
	mov	local01, result1
	cmps	local01, #0 wc,wz
 if_b	sub	pc, #4*(($+1) - LR__0006)
	mov	result1, local01
	mov	sp, fp
	call	#popregs_
_Parallax_serial_terminal_charin_ret
	call	#LMM_RET

_Parallax_serial_terminal_rxcheck
	neg	_var01, #1
	add	objptr, #8
	rdlong	_var02, objptr
	sub	objptr, #4
	rdlong	_var03, objptr
	sub	objptr, #4
	cmp	_var02, _var03 wz
 if_e	add	pc, #4*(LR__0007 - ($+1))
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
LR__0007
	mov	result1, _var01
_Parallax_serial_terminal_rxcheck_ret
	call	#LMM_RET

_Jz_dmx_driver_start
	mov	arg01, imm_115200_
	call	#LMM_CALL
	long	@@@_Parallax_serial_terminal_start
	mov	arg01, #1
	mov	arg02, #8
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_startdmx
_Jz_dmx_driver_start_ret
	call	#LMM_RET

_Jz_dmx_driver_startdmx
	mov	COUNT_, #3
	call	#pushregs_
	rdlong	result1, #0
	mov	muldiva_, result1
	mov	muldivb_, imm_1000000_
	call	#divide_
	mov	local01, muldivb_
	rdlong	result1, #0
	mov	muldiva_, result1
	mov	muldivb_, imm_250000_
	call	#divide_
	add	objptr, #224
	wrlong	muldivb_, objptr
	sub	objptr, #224
	mov	muldiva_, local01
	mov	muldivb_, #90
	call	#multiply_
	add	objptr, #228
	wrlong	muldiva_, objptr
	mov	local02, local01
	shl	local02, #1
	add	local02, local01
	shl	local02, #2
	add	objptr, #4
	wrlong	local02, objptr
	add	objptr, #4
	wrlong	arg01, objptr
	add	objptr, #4
	wrlong	arg02, objptr
	add	objptr, #16
	mov	local02, objptr
	sub	objptr, #12
	wrlong	local02, objptr
	add	objptr, imm_1038_
	mov	local02, objptr
	sub	objptr, imm_1034_
	wrlong	local02, objptr
	add	objptr, #8
	mov	arg01, objptr
	sub	objptr, #256
	mov	arg02, #0
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytefill
	add	objptr, imm_769_
	mov	arg01, objptr
	sub	objptr, imm_513_
	mov	arg02, objptr
	sub	objptr, #256
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytemove
	add	objptr, imm_1282_
	mov	arg01, objptr
	sub	objptr, imm_513_
	mov	arg02, objptr
	sub	objptr, imm_769_
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytemove
	call	#LMM_CALL
	long	@@@_Jz_dmx_driver_stop
	locknew	result1
	mov	local03, result1
	add	objptr, #252
	wrlong	local03, objptr
	mov	arg02, ptr__Jz_dmx_driver_dat__
	sub	objptr, #28
	mov	arg03, objptr
	sub	objptr, #224
	mov	arg01, #30
	call	#LMM_CALL
	long	@@@__system___coginit
	add	result1, #1
	add	objptr, #220
	wrlong	result1, objptr
	sub	objptr, #220
	mov	sp, fp
	call	#popregs_
_Jz_dmx_driver_startdmx_ret
	call	#LMM_RET

_Jz_dmx_driver_stop
	mov	COUNT_, #2
	call	#pushregs_
	add	objptr, #220
	rdlong	local01, objptr wz
	sub	objptr, #220
 if_e	add	pc, #4*(LR__0008 - ($+1))
	add	objptr, #220
	rdlong	arg01, objptr
	mov	local02, #0
	wrlong	local02, objptr
	sub	objptr, #220
	sub	arg01, #1
	cogstop	arg01
	mov	result1, #0
LR__0008
	mov	sp, fp
	call	#popregs_
_Jz_dmx_driver_stop_ret
	call	#LMM_RET

_Jz_dmx_driver_putreceive
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0010-@@@LR__0009)
LR__0009
	add	objptr, #252
	rdlong	arg01, objptr
	sub	objptr, #252
	lockset	arg01 wc
	muxc	result1, imm_4294967295_
	cmp	result1, #0 wz
 if_ne	jmp	#LMM_FCACHE_START + (LR__0009 - LR__0009)
LR__0010
	add	objptr, #256
	mov	arg01, objptr
	add	objptr, imm_1026_
	mov	arg02, objptr
	sub	objptr, imm_1282_
	mov	arg03, imm_513_
	call	#LMM_CALL
	long	@@@__system__bytemove
	add	objptr, #252
	rdlong	arg01, objptr
	sub	objptr, #252
	lockclr	arg01 wc
	muxc	result1, imm_4294967295_
_Jz_dmx_driver_putreceive_ret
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
 if_e	add	pc, #4*(LR__0013 - ($+1))
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0012-@@@LR__0011)
LR__0011
	wrlong	arg02, arg01
	add	arg01, #4
	djnz	arg03, #LMM_FCACHE_START + (LR__0011 - LR__0011)
LR__0012
LR__0013
__system__longfill_ret
	call	#LMM_RET

__system__bytefill
	cmp	arg03, #0 wz
 if_e	add	pc, #4*(LR__0016 - ($+1))
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0015-@@@LR__0014)
LR__0014
	wrbyte	arg02, arg01
	add	arg01, #1
	djnz	arg03, #LMM_FCACHE_START + (LR__0014 - LR__0014)
LR__0015
LR__0016
__system__bytefill_ret
	call	#LMM_RET

__system__bytemove
	mov	_var01, arg01
	cmp	arg03, #0 wz
 if_e	add	pc, #4*(LR__0019 - ($+1))
	call	#LMM_FCACHE_LOAD
	long	(@@@LR__0018-@@@LR__0017)
LR__0017
	rdbyte	_var02, arg02
	wrbyte	_var02, arg01
	add	arg01, #1
	add	arg02, #1
	djnz	arg03, #LMM_FCACHE_START + (LR__0017 - LR__0017)
LR__0018
LR__0019
	mov	result1, _var01
__system__bytemove_ret
	call	#LMM_RET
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
	byte	$f0, $19, $bd, $a0, $8c, $20, $bd, $08, $04, $18, $fd, $80, $8c, $22, $bd, $08
	byte	$04, $18, $fd, $80, $8c, $24, $bd, $08, $04, $18, $fd, $80, $8c, $1a, $bd, $08
	byte	$01, $36, $fd, $a0, $8d, $36, $bd, $2c, $04, $18, $fd, $80, $8c, $1a, $bd, $08
	byte	$01, $40, $fd, $a0, $8d, $40, $bd, $2c, $04, $18, $fd, $80, $8c, $26, $bd, $08
	byte	$04, $18, $fd, $80, $8c, $28, $bd, $08, $04, $18, $fd, $80, $8c, $2a, $bd, $08
	byte	$9b, $e8, $bf, $68, $00, $18, $fd, $a0, $9b, $18, $bd, $68, $08, $18, $fd, $68
	byte	$8c, $ec, $bf, $68, $54, $38, $fd, $a0, $9c, $42, $bd, $5c, $f2, $41, $3d, $61
	byte	$1a, $00, $70, $5c, $f1, $3b, $bd, $a0, $91, $3a, $bd, $80, $9c, $42, $bd, $5c
	byte	$f2, $41, $3d, $61, $1a, $00, $70, $5c, $9d, $1a, $bd, $a0, $f1, $1b, $bd, $84
	byte	$00, $1a, $7d, $c1, $1f, $00, $4c, $5c, $9c, $42, $bd, $5c, $f2, $41, $3d, $61
	byte	$26, $00, $4c, $5c, $f1, $3b, $bd, $a0, $92, $3a, $bd, $80, $9c, $42, $bd, $5c
	byte	$f2, $41, $3d, $61, $1a, $00, $4c, $5c, $9d, $1a, $bd, $a0, $f1, $1b, $bd, $84
	byte	$00, $1a, $7d, $c1, $2b, $00, $4c, $5c, $9c, $42, $bd, $5c, $f2, $41, $3d, $61
	byte	$32, $00, $70, $5c, $00, $2e, $fd, $a0, $94, $1e, $bd, $a0, $9c, $42, $bd, $5c
	byte	$f2, $41, $3d, $61, $37, $00, $70, $5c, $08, $3c, $fd, $a0, $90, $3a, $bd, $a0
	byte	$01, $3a, $fd, $28, $f1, $3b, $bd, $80, $90, $3a, $bd, $80, $9c, $42, $bd, $5c
	byte	$9d, $1a, $bd, $a0, $f1, $1b, $bd, $84, $00, $1a, $7d, $c1, $3f, $00, $4c, $5c
	byte	$f2, $41, $3d, $61, $01, $3e, $fd, $30, $3e, $3c, $fd, $e4, $18, $3e, $fd, $28
	byte	$ff, $3e, $fd, $60, $06, $2a, $7d, $0e, $49, $00, $54, $5c, $8f, $3e, $3d, $00
	byte	$07, $2a, $7d, $0c, $01, $1e, $fd, $80, $01, $2e, $fd, $80, $01, $1c, $fd, $a0
	byte	$09, $1c, $fd, $2c, $97, $1c, $3d, $85, $37, $00, $4c, $5c, $1a, $00, $7c, $5c
	byte	$a1, $38, $bd, $5c, $9b, $e8, $bf, $64, $f1, $31, $bd, $a0, $91, $30, $bd, $80
	byte	$a1, $38, $bd, $5c, $98, $1a, $bd, $a0, $f1, $1b, $bd, $84, $00, $1a, $7d, $c1
	byte	$58, $00, $4c, $5c, $9b, $e8, $bf, $68, $f1, $31, $bd, $a0, $92, $30, $bd, $80
	byte	$a1, $38, $bd, $5c, $98, $1a, $bd, $a0, $f1, $1b, $bd, $84, $00, $1a, $7d, $c1
	byte	$60, $00, $4c, $5c, $00, $2c, $fd, $a0, $93, $18, $bd, $a0, $01, $2c, $fd, $80
	byte	$06, $2a, $7d, $0e, $68, $00, $54, $5c, $93, $34, $bd, $00, $07, $2a, $7d, $0c
	byte	$01, $26, $fd, $80, $03, $1c, $fd, $a0, $08, $1c, $fd, $2c, $8e, $34, $bd, $68
	byte	$02, $34, $fd, $2c, $01, $34, $fd, $68, $0c, $32, $fd, $a0, $f1, $31, $bd, $a0
	byte	$01, $34, $fd, $29, $9b, $e8, $bf, $70, $90, $30, $bd, $80, $a1, $38, $bd, $5c
	byte	$98, $1a, $bd, $a0, $f1, $1b, $bd, $84, $00, $1a, $7d, $c1, $77, $00, $4c, $5c
	byte	$74, $32, $fd, $e4, $01, $1c, $fd, $a0, $09, $1c, $fd, $2c, $96, $1c, $3d, $85
	byte	$67, $00, $4c, $5c, $8c, $26, $bd, $a0, $9b, $e8, $bf, $68, $f1, $31, $bd, $a0
	byte	$98, $1a, $bd, $a0, $92, $1a, $bd, $80, $a1, $38, $bd, $5c, $98, $1a, $bd, $a0
	byte	$f1, $1b, $bd, $84, $00, $1a, $7d, $c1, $86, $00, $4c, $5c, $54, $00, $7c, $5c
objmem
	long	0[560]
stackspace
	long	0[1]
	org	COG_BSS_START
_var01
	res	1
_var02
	res	1
_var03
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
muldiva_
	res	1
muldivb_
	res	1
LMM_RETREG
	res	1
LMM_FCACHE_START
	res	97
LMM_FCACHE_END
	fit	496
