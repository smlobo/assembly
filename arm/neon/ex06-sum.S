// ex06-sum.S
// C signature: float sum_f32(const float* p, size_t n);   // n may be 0
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(sum_f32)
    .p2align    2
    FUNC_TYPE(SYM(sum_f32))
SYM(sum_f32):
    scvtf   s0, wzr
LABEL(loopBegin):
    cmp     x1, xzr
    b.eq    LABEL(loopEnd)
    ldr     s1, [x0], #4
    fadd    s0, s0, s1
    sub     x1, x1, #1
    b       LABEL(loopBegin)
LABEL(loopEnd):
    ret
    FUNC_SIZE(SYM(sum_f32))

STACK_NOTE
