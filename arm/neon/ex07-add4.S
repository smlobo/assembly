// ex07-add4.S
// C signature: void add4(float* c, const float* a, const float* b);   // c[0..3] = a[0..3] + b[0..3]
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(add4)
    .p2align    2
    FUNC_TYPE(SYM(add4))
SYM(add4):
    ld1     {v0.4s}, [x1]
    ldr     q1, [x2]
    fadd    v0.4s, v0.4s, v1.4s
    st1     {v0.4s}, [x0]
    ret
    FUNC_SIZE(SYM(add4))

STACK_NOTE
