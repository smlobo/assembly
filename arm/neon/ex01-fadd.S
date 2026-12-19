// ex01-fadd.S : 
// C signature:
//   float fadd_s(float a, float b);
//   float fadd_d(float a, float b);
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(fadd_s)
    .p2align    2
    FUNC_TYPE(SYM(fadd_s))
SYM(fadd_s):
    fadd    s0, s0, s1
    ret
    FUNC_SIZE(SYM(fadd_s))

    .globl      SYM(fadd_d)
    .p2align    2
    FUNC_TYPE(SYM(fadd_d))
SYM(fadd_d):
    fadd    d0, d0, d1
    ret
    FUNC_SIZE(SYM(fadd_d))

STACK_NOTE
