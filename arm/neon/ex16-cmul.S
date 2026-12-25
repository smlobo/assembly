// ex16-cmul
// C signature: 
// void cmul(float* out, const float* a, const float* b, size_t n);
// n complex numbers stored as [re, im, re, im, ...]; n % 4 == 0

#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(cmul)
    .p2align    2
    FUNC_TYPE(SYM(cmul))
SYM(cmul):
LABEL(loopBegin):
    ld2     {v0.4s, v1.4s}, [x1], #32
    ld2     {v2.4s, v3.4s}, [x2], #32
    fmul    v4.4s, v0.4s, v2.4s     // ar * br
    fmls    v4.4s, v1.4s, v3.4s     // ar * br - ai * bi
    fmul    v5.4s, v0.4s, v3.4s     // ar * bi
    fmla    v5.4s, v1.4s, v2.4s     // ar * bi + ai * br
    st2     {v4.4s, v5.4s}, [x0], #32
    subs    x3, x3, #4
    b.ne    LABEL(loopBegin)
    ret
    FUNC_SIZE(SYM(cmul))

STACK_NOTE
