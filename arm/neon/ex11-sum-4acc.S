// ex11-sum-4acc.S
// C signature: float sum_vec(const float* p, size_t n);   // n % 4 == 0, n >= 4
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(sum_vec)
    .p2align    2
    FUNC_TYPE(SYM(sum_vec))
SYM(sum_vec):
    movi    v0.2d, #0
    movi    v1.2d, #0
    movi    v2.2d, #0
    movi    v3.2d, #0
LABEL(loopBegin):
    ld1     {v4.4s}, [x0], #16
    ld1     {v5.4s}, [x0], #16
    ld1     {v6.4s}, [x0], #16
    ld1     {v7.4s}, [x0], #16
    fadd    v0.4s, v0.4s, v4.4s
    fadd    v1.4s, v1.4s, v5.4s
    fadd    v2.4s, v2.4s, v6.4s
    fadd    v3.4s, v3.4s, v7.4s
    subs    x1, x1, #16
    b.ne    LABEL(loopBegin)
    fadd    v0.4s, v0.4s, v1.4s
    fadd    v2.4s, v2.4s, v3.4s
    fadd    v0.4s, v0.4s, v2.4s
    faddp   v0.4s, v0.4s, v0.4s
    faddp   s0, v0.2s
    ret
    FUNC_SIZE(SYM(sum_vec))

STACK_NOTE
