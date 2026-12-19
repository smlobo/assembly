// ex09-saxpy-tail.S
// C signature: void saxpy(float* y, const float* x, float a, size_t n);   // y += a*x, n % 4 == 0
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(saxpy)
    .p2align    2
    FUNC_TYPE(SYM(saxpy))
SYM(saxpy):
    mov     w3, w2
LABEL(loopBegin):
    cmp     w2, #3
    b.le    LABEL(loopEnd)
    ld1     {v2.4s}, [x0]
    ld1     {v1.4s}, [x1], #16
    fmla    v2.4s, v1.4s, v0.s[0]
    st1     {v2.4s}, [x0], #16
    sub     w2, w2, #4
    b       LABEL(loopBegin)
LABEL(loopEnd):
    and     w3, w3, #3
LABEL(tailLoopBegin):
    cmp     w3, wzr
    b.eq    LABEL(tailLoopEnd)
    ldr     s2, [x0]
    ldr     s1, [x1], #4
    fmadd   s2, s1, s0, s2
    str     s2, [x0], #4
    sub     w3, w3, #1
    b       LABEL(tailLoopBegin)
LABEL(tailLoopEnd):
    ret
    FUNC_SIZE(SYM(saxpy))

STACK_NOTE
