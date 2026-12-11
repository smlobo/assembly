// main calling a function

    .globl  do_add
    .p2align    2
do_add:
    add w0, w0, w1
    ret

	.globl	main
    .globl  _main
	.p2align	2
main:
_main:
    stp x29, x30, [sp, #-16]!   // prologue
    mov x29, sp                 // sp & fp are the same due to no locals
    mov w0, #30
    mov w1, #12
    bl do_add
    ldp x29, x30, [sp], #16     // epilogue
	ret
