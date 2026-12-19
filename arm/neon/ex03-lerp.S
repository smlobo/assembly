// ex03-lerp
// C signature: float lerp(float a, float b, float t);   // a + t*(b - a)
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(lerp)
    .p2align    2
    FUNC_TYPE(SYM(lerp))
SYM(lerp):
    fsub    s1, s1, s0
    fmadd   s0, s2, s1, s0
    ret
    FUNC_SIZE(SYM(lerp))

STACK_NOTE
