// main calling printf (variadic)

    .section    __TEXT,__text
    .globl  _main
    .p2align    2
_main:
	sub	sp, sp, #32             // reserve 32 bytes for the current stack
	stp	x29, x30, [sp, #16]     // save fp (x29) & lr (x30) at the bottom of 
                                // the current stack frame
	add	x29, sp, #16            // set the fp to the bottom of the current
	                            // stack
	mov	w8, #42
    str x8, [sp]                // Apple varargs on the stack
	adrp	x0, fmt@PAGE
	add	x0, x0, fmt@PAGEOFF
	bl	_printf
    mov w0, #0
    ldp x29, x30, [sp, #16]     // restore fp & lr
    add sp, sp, #32             // restore the sp
	ret

	.section	__TEXT,__cstring
fmt:
	.asciz	"result = %d\n"
