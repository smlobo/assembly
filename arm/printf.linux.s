// main calling printf (variadic)

    .section    .text
    .globl  main
    .p2align    2
main:
	sub	sp, sp, #16             // reserve 16 bytes for the current stack
	stp	x29, x30, [sp, #16]     // save fp (x29) & lr (x30) at the bottom of 
                                // the current stack frame
	add	x29, sp, #16            // set the fp to the bottom of the current
	                            // stack
	mov	w1, #42                 // Linux varargs in registers
	adrp	x0, fmt
	add	x0, x0, :lo12:fmt
	bl	printf
    mov w0, #0
    ldp x29, x30, [sp, #16]     // restore fp & lr
    add sp, sp, #16             // restore the sp
	ret

	.section	.rodata
fmt:
	.asciz	"result = %d\n"
