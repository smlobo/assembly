// ex05-select.S
// C signature:
// float relu(float x);     // x > 0 ? x : 0    — use fcmp + fcsel, no branch
// float clamp(float x, float lo, float hi);
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(relu)
    .p2align    2
    FUNC_TYPE(SYM(relu))
SYM(relu):
    fcmp    s0, #0.0
    scvtf   s1, wzr
    fcsel   s0, s0, s1, gt
    ret
    FUNC_SIZE(SYM(relu))

    .globl      SYM(relu_clang)
    .p2align    2
    FUNC_TYPE(SYM(relu_clang))
SYM(relu_clang):
    movi    d1, #0
    fmaxnm  s0, s0, s1
    ret
    FUNC_SIZE(SYM(relu_clang))

    .globl      SYM(clamp)
    .p2align    2
    FUNC_TYPE(SYM(clamp))
SYM(clamp):
    fcmp    s0, s2
    fcsel   s0, s2, s0, gt
    fcmp    s0, s1
    fcsel   s0, s1, s0, lt
    ret
    FUNC_SIZE(SYM(clamp))

STACK_NOTE
