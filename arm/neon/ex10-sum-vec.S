// ex10-sum-vec.S
// C signature: float sum_vec(const float* p, size_t n);   // n % 4 == 0, n >= 4
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(sum_vec)
    .p2align    2
    FUNC_TYPE(SYM(sum_vec))
SYM(sum_vec):
    movi    v0.2d, #0
LABEL(loopBegin):
    ld1     {v1.4s}, [x0], #16
    fadd    v0.4s, v0.4s, v1.4s
    subs    x1, x1, #4
    b.ne    LABEL(loopBegin)
    faddp   v0.4s, v0.4s, v0.4s
    faddp   s0, v0.2s
    ret
    FUNC_SIZE(SYM(sum_vec))

STACK_NOTE
