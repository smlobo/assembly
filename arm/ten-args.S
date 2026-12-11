// calling convention; > 8 args
#include "platform.h"

#ifdef __APPLE__
#define ARG10_OFF 4
#else
#define ARG10_OFF 8
#endif

    .p2align    2
ten_args:
    ldr w9, [sp]
    ldr w10, [sp, #ARG10_OFF]   // 10th arg; sp unchanged
    stp x29, x30, [sp, #-16]!   // prologue
    mov x29, sp                 // sp & fp are the same due to no locals
    add w0, w0, w1
    add w0, w0, w2
    add w0, w0, w3
    add w0, w0, w4
    add w0, w0, w5
    add w0, w0, w6
    add w0, w0, w7
    add w0, w0, w9
    add w0, w0, w10
    bl SYM(print_int_result)
    ldp x29, x30, [sp], #16     // epilogue
    ret

	.globl SYM(main)
	.p2align	2
SYM(main):
    sub sp, sp, #32             // reserve 32 bytes for the current stack
    stp x29, x30, [sp, #16]     // save fp (x29) & lr (x30) at the bottom of 
                                // the current stack frame
    add x29, sp, #16            // set the fp to the bottom of the current
                                // stack
    mov w0, #1
    mov w1, #2
    mov w2, #3
    mov w3, #4
    mov w4, #5
    mov w5, #6
    mov w6, #7
    mov w7, #8
    mov w9, #9
    mov w10, #10
    str w9, [sp]                // passed on the stack
    str w10, [sp, #ARG10_OFF]   // stack int: Apple 4B; Linux 8B
    bl ten_args
    mov w0, #0
    ldp x29, x30, [sp, #16]     // restore fp & lr
    add sp, sp, #32             // restore the sp
	ret
