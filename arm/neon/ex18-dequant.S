// ex18-dequant
// C signature:
// void dequant_i8(float* out, const int8_t* in, float scale, size_t n);
//   out = in * scale, n % 16 == 0

#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(dequant_i8)
    .p2align    2
    FUNC_TYPE(SYM(dequant_i8))
SYM(dequant_i8):
LABEL(loopBegin):
    ld1     {v1.16b}, [x1], #16     // v1.b[0] = in[i] to v1.b[15] = in[i+15]
    sxtl    v2.8h, v1.8b            // v2.h[0] = (int16)v1.b[0] ...
    sxtl2   v3.8h, v1.16b           // v3.h[0] = (int16)v1.b[8] ...
    sxtl    v4.4s, v2.4h            // v4.s[0] = (int32)v2.h[0] ...
    sxtl2   v5.4s, v2.8h            // v5.s[0] = (int32)v2.h[4] ...
    sxtl    v6.4s, v3.4h            // v6.s[0] = (int32)v3.h[0] ...
    sxtl2   v7.4s, v3.8h            // v7.s[0] = (int32)v3.h[4] ...
    scvtf   v1.4s, v4.4s            // v1.s[0] = (float)v4.s[0] ...
    scvtf   v2.4s, v5.4s
    scvtf   v3.4s, v6.4s
    scvtf   v4.4s, v7.4s
    fmul    v1.4s, v1.4s, v0.s[0]   // v1.s[0] *= v0.s[0] to v1.s[3] *= v0.s[0]
    fmul    v2.4s, v2.4s, v0.s[0]
    fmul    v3.4s, v3.4s, v0.s[0]
    fmul    v4.4s, v4.4s, v0.s[0]
    st1     {v1.4s-v4.4s}, [x0], #64 // out[i] = v1.s[0] to out[i+3] = v1.s[3]
    subs    x2, x2, #16
    b.ne    LABEL(loopBegin)
    ret
    FUNC_SIZE(SYM(dequant_i8))

STACK_NOTE
