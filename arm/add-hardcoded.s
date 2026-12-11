// main return 42

	.globl	main
    .globl  _main
	.p2align	2
main:
_main:
    mov w0, #40
	add	w0, w0, #2
	ret
