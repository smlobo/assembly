// ex13-max-relu.S
// C signature: 
// float max_vec(const float* p, size_t n);   // n % 4 == 0, n >= 4
// void  relu_vec(float* p, size_t n);        // in place, n % 4 == 0
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(max_vec)
    .p2align    2
    FUNC_TYPE(SYM(max_vec))
SYM(max_vec):
    ld1     {v0.4s}, [x0], #16
    sub     w1, w1, #4
LABEL(loopBegin):
    cmp     w1, wzr
    b.eq    LABEL(loopEnd)
    ld1     {v1.4s}, [x0], #16
    fmax    v0.4s, v0.4s, v1.4s
    sub     w1, w1, #4
    b       LABEL(loopBegin)
LABEL(loopEnd):
    fmaxv   s0, v0.4s
    ret
    FUNC_SIZE(SYM(max_vec))

    .globl      SYM(relu_vec)
    .p2align    2
    FUNC_TYPE(SYM(relu_vec))
SYM(relu_vec):
LABEL(reluLoopBegin):
    ld1     {v0.4s}, [x0]
    movi    d1, #0
    fmax    v0.4s, v0.4s, v1.4s
    st1     {v0.4s}, [x0], #16
    subs    w1, w1, #4
    b.ne    LABEL(reluLoopBegin)
    ret
    FUNC_SIZE(SYM(relu_vec))

STACK_NOTE
