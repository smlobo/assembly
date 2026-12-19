// ex08-saxpy.S
// C signature: void saxpy(float* y, const float* x, float a, size_t n);   // y += a*x, n % 4 == 0
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(saxpy)
    .p2align    2
    FUNC_TYPE(SYM(saxpy))
SYM(saxpy):
LABEL(loopBegin):
    cmp     w2, wzr
    b.eq    LABEL(loopEnd)
    ld1     {v2.4s}, [x0]
    ld1     {v1.4s}, [x1], #16
    fmla    v2.4s, v1.4s, v0.s[0]
    st1     {v2.4s}, [x0], #16
    sub     w2, w2, #4
    b       LABEL(loopBegin)
LABEL(loopEnd):
    ret
    FUNC_SIZE(SYM(saxpy))

STACK_NOTE
