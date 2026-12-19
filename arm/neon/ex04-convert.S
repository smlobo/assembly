// ex04-convert.S
// C signature: 
// int32_t round_to_int(float x);    // round to nearest, ties to even: 2.5 -> 2, 3.5 -> 4
// int32_t trunc_to_int(float x);    // C cast semantics: 1.7 -> 1, -1.7 -> -1
// float   int_to_float(int32_t x);
// double  float_to_double(float x);
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(round_to_int)
    .p2align    2
    FUNC_TYPE(SYM(round_to_int))
SYM(round_to_int):
    fcvtns  w0, s0
    ret
    FUNC_SIZE(SYM(round_to_int))

    .globl      SYM(trunc_to_int)
    .p2align    2
    FUNC_TYPE(SYM(trunc_to_int))
SYM(trunc_to_int):
    fcvtzs  w0, s0
    ret
    FUNC_SIZE(SYM(trunc_to_int))

    .globl      SYM(int_to_float)
    .p2align    2
    FUNC_TYPE(SYM(int_to_float))
SYM(int_to_float):
    scvtf   s0, w0
    ret
    FUNC_SIZE(SYM(int_to_float))

    .globl      SYM(float_to_double)
    .p2align    2
    FUNC_TYPE(SYM(float_to_double))
SYM(float_to_double):
    fcvt    d0, s0
    ret
    FUNC_SIZE(SYM(float_to_double))

STACK_NOTE
