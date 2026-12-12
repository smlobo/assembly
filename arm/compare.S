// if-else_if-else
#include "platform.h"

    .section    TEXT_SECTION
    .p2align    2
    FUNC_TYPE(SYM(even_odd_zero))
SYM(even_odd_zero):
    stp     x29, x30, [sp, #-16]!   // no locals on the stack
    mov     x29, sp
    cmp     w0, wzr                 // check if zero
    b.ne    LABEL(notZero)
    adrp    x0, PAGE(zero)
    add     x0, x0, PAGEOFF(zero)
    bl      SYM(printf)
    b       LABEL(exit)
LABEL(notZero):
    tst     w0, #1
    b.ne    LABEL(odd)
    adrp    x0, PAGE(even)
    add     x0, x0, PAGEOFF(even)
    bl      SYM(printf)
    b       LABEL(exit)
LABEL(odd):
    adrp    x0, PAGE(odd)
    add     x0, x0, PAGEOFF(odd)
    bl      SYM(printf)
LABEL(exit):
    ldp     x29, x30, [sp], #16
    ret
    FUNC_SIZE(SYM(even_odd_zero))

    .globl      SYM(main)
    .p2align    2
    FUNC_TYPE(SYM(main))
SYM(main):
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     w0, wzr
    bl      SYM(even_odd_zero)
    mov     w0, #22
    bl      SYM(even_odd_zero)
    mov     w0, #-13
    bl      SYM(even_odd_zero)
    mov     w0, wzr
    ldp     x29, x30, [sp], #16
    ret
    FUNC_SIZE(SYM(main))

    .section    ROSTR_SECTION
zero:
    .asciz "zero\n"
even:
    .asciz "even\n"
odd:
    .asciz "odd\n"

STACK_NOTE
