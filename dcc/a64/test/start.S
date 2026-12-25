// start.S - runs a dcc unit on QEMU's virt machine: big-endian, MMU on,
// 32-bit addresses; the kernel's user page (docs/sau31-native-format.md, 8)
// in imitation, for native routines only.  EL1 throughout.
	.text
	.globl	_start
_start:
	mrs	x0, sctlr_el1
	orr	x0, x0, #(1 << 25)		// EE: big-endian data
	bic	x0, x0, #(1 << 1)		// A: no alignment faults
	msr	sctlr_el1, x0
	isb
	mov	x0, #(3 << 20)
	msr	cpacr_el1, x0
	adr	x0, vectors
	msr	vbar_el1, x0
	ldr	x1, =stack_top
	mov	sp, x1
	// the page to its frame
	adr	x0, page
	ldr	x1, =page_frame
	mov	x2, #4096
1:	ldr	x3, [x0], #8
	str	x3, [x1], #8
	subs	x2, x2, #8
	b.ne	1b
	// 1 GB blocks: device, memory; the page through two tables more
	ldr	x0, =l1
	ldr	x1, =l2
	ldr	x2, =l3
	ldr	x3, =page_frame
	orr	x4, x1, #3
	str	x4, [x0]
	mov	x4, #0x40000000
	movk	x4, #0x705
	str	x4, [x0, #8]
	// l2: all device blocks but the one that has the page
	mov	x5, #0
	movz	x4, #0x401
2:	str	x4, [x1, x5, lsl #3]
	add	x4, x4, #0x200000
	add	x5, x5, #1
	cmp	x5, #512
	b.ne	2b
	orr	x4, x2, #3
	str	x4, [x1, #(0x1e1 * 8)]		// 3C200000
	orr	x4, x3, #0x700
	orr	x4, x4, #3
	str	x4, [x2, #(0x1ff * 8)]		// 3C3FF000
	mov	x4, #0xff00			// 0 device, 1 normal
	msr	mair_el1, x4
	ldr	x4, =0x80803519			// 39 bits, 4 KB, inner shareable
	msr	tcr_el1, x4
	msr	ttbr0_el1, x0
	tlbi	vmalle1
	dsb	sy
	isb
	mrs	x0, sctlr_el1
	orr	x0, x0, #1
	msr	sctlr_el1, x0
	isb
	mov	x29, #0
	bl	c_start
	.globl	stop
stop:	ldr	w0, =0x84000008			// PSCI: off
	hvc	#0
	b	.

	.p2align 11
vectors:
	.rept 16
	mrs	x0, esr_el1
	mrs	x1, elr_el1
	mrs	x2, far_el1
	b	fault
	.p2align 7
	.endr

	.p2align 12
page:	.org	page + 0x20
	ldr	w17, [x16, #4]
	ldr	w17, [x17, #4]
	br	x17
	.org	page + 0x40
	mov	w12, w16
	mov	w16, w17
	mov	w17, w12
	ldr	w11, [x16, #4]
	br	x11
	.macro counter at, size, op
	.org	page + \at
	ldr\size w3, [x0]
	\op	w4, w3, w1
	str\size w4, [x0]
	ret
	.endm
	counter	0x100, , add
	counter	0x120, , bic
	counter	0x140, , orr
	counter	0x160, , eor
	counter	0x200, h, add
	counter	0x220, h, bic
	counter	0x240, h, orr
	counter	0x260, h, eor
	counter	0x300, b, add
	counter	0x320, b, bic
	counter	0x340, b, orr
	counter	0x360, b, eor
	.org	page + 4096

// C's routines behind descriptors.  printf takes the block; the others show
// what arrived in the registers.
	.macro routine name, to, flags
	.globl	\name
\name:	.hword	0xa31f, \flags
	.word	\to
	.word	0, 0
	.endm
	.data
	.p2align 2
	routine	printf, printf_block, 0x11
	routine	sqrt, sqrt_hidden, 0
	routine	setjmp, c_setjmp, 0x11
	routine	longjmp, c_longjmp, 0x10
	routine	startup, c_startup, 0
	routine	same_ss, c_same, 1
	routine	same_us, c_same, 1
	routine	same_sc, c_same, 1
	routine	same_uc, c_same, 1
	.text
	.macro plain name, flags		// dots.c's: the routine with a _ more
	.data
	routine	\name, 1f, \flags
	.text
	.weak	"\name\()_.entry"
1:	b	"\name\()_.entry"
	.endm
	plain	plain3, 1
	plain	plain_d, 0
	plain	plain12, 1
	plain	plain_f, 1
	plain	plain_s, 0
	plain	plain_t, 1
c_same:	ret				// the argument's register as it came
	.weak	"<apollo_c_startup>.entry"
c_startup:					// what cc adds to a file with `main'
	b	"<apollo_c_startup>.entry"
printf_block:
	mov	x0, x9
	b	c_printf
c_setjmp:					// the buffer's address is in the block
	ldr	w0, [x9]
	mov	x1, sp
	stp	x29, x30, [x0]
	stp	x1, x19, [x0, #16]
	stp	x20, x21, [x0, #32]
	str	d8, [x0, #48]
	mov	w0, #0
	ret
c_longjmp:
	ldp	w1, w0, [x9]
	ldp	x29, x30, [x1]
	ldp	x2, x19, [x1, #16]
	ldp	x20, x21, [x1, #32]
	ldr	d8, [x1, #48]
	mov	sp, x2
	ret
sqrt_hidden:					// a double's result: x0 its place
	fsqrt	d0, d0
	str	d0, [x0]
	ret

	.bss
	.p2align 12
l1:	.zero	4096
l2:	.zero	4096
l3:	.zero	4096
page_frame:
	.zero	4096
	.zero	262144
stack_top:
