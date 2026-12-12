// loop over an array and return the sum
#include "platform.h"

    .section    TEXT_SECTION
    .p2align    2
    FUNC_TYPE(SYM(loop_sum))
SYM(loop_sum):
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     x0, #0
    mov     x1, #0
LABEL(loopBegin):
    cmp     x1, #5
    b.eq    LABEL(loopEnd)
    adrp    x2, PAGE(SYM(local_array))
    add     x2, x2, PAGEOFF(SYM(local_array))
    ldr     x2, [x2, x1, lsl #3]
    add     x0, x0, x2
    add     x1, x1, #1
    b       LABEL(loopBegin)

LABEL(loopEnd):
    ldp     x29, x30, [sp], #16
    ret
    FUNC_SIZE(SYM(loop_sum))

    .globl      SYM(main)
    .p2align    2
    FUNC_TYPE(SYM(main))
SYM(main):
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    bl      SYM(loop_sum)
    bl      SYM(print_int_result)
    mov     x0, #0
    ldp     x29, x30, [sp], #16
    ret
    FUNC_SIZE(SYM(main))

    .section    DATA_SECTION
    .p2align    4
SYM(local_array):
    .xword 1
    .xword 2
    .xword 3
    .xword 4
    .xword 5

STACK_NOTE
