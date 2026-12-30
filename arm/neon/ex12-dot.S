// ex12-dot.S
// C signature: float dot(const float* a, const float* b, size_t n);   // n % 4 == 0
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(dot)
    .p2align    2
    FUNC_TYPE(SYM(dot))
SYM(dot):
    movi    v0.2d, #0
LABEL(loopBegin):
    ld1     {v1.4s}, [x0], #16
    ld1     {v2.4s}, [x1], #16
    fmla    v0.4s, v1.4s, v2.4s
    subs    x2, x2, #4
    b.ne    LABEL(loopBegin)
    faddp   v0.4s, v0.4s, v0.4s
    faddp   s0, v0.2s
    ret
    FUNC_SIZE(SYM(dot))

STACK_NOTE
