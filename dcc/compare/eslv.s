| fpp_$eslv for cg_asn_$inline_move_is_best: x * 1.5 against y, both integers taken
| as singles (denormals), as a 68881 has it; fpp.s takes them as 0.
	.text
	.globl	ESLV_881
ESLV_881:
	move.l	(%sp),%a1
	cmp.l	#0x002c3fc0,(%a1)
	jne	FPP_$ESLV
	cmp.l	#0x00000048,4(%a1)
	jne	FPP_$ESLV
	addq.l	#4,%sp
	move.l	(%sp)+,%d0
	move.l	%d0,%d1
	add.l	%d0,%d0
	add.l	%d1,%d0
	move.l	(%sp)+,%d1
	add.l	%d1,%d1
	cmp.l	%d1,%d0
	jmp	8(%a1)
