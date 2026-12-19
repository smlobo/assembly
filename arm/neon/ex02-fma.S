// ex02-fma:
// C signature: double fma_d(double a, double b, double c);   // a*b + c with ONE rounding
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(fma_d)
    .p2align    2
    FUNC_TYPE(SYM(fma_d))
SYM(fma_d):
    fmadd   d0, d0, d1, d2
    ret
    FUNC_SIZE(SYM(fma_d))

STACK_NOTE
