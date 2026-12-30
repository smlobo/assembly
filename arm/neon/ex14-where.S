// ex14-where.S
// C signature:
// void where_gt0(float* out, const float* cond, const float* a, const float* b, 
//                size_t n);
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(where_gt0)
    .p2align    2
    FUNC_TYPE(SYM(where_gt0))
SYM(where_gt0):
LABEL(loopBegin):
    ld1     {v0.4s}, [x1], #16
    ld1     {v1.4s}, [x2], #16
    ld1     {v2.4s}, [x3], #16
    fcmgt   v0.4s, v0.4s, #0.0
    bsl     v0.16b, v1.16b, v2.16b
    st1     {v0.4s}, [x0], #16
    subs    x4, x4, #4
    b.ne    LABEL(loopBegin)
    ret
    FUNC_SIZE(SYM(where_gt0))

STACK_NOTE
