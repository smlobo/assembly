// ex17-dot-i8
// C signature:
// int32_t dot_i8(const int8_t* a, const int8_t* b, size_t n);
//      n % 16 == 0
// int32_t dot_i8_sdot(const int8_t* a, const int8_t* b, size_t n);
//      same, using sdot

#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(dot_i8)
    .p2align    2
    FUNC_TYPE(SYM(dot_i8))
SYM(dot_i8):
    movi    v0.2d, #0               // v0.4s = 0
LABEL(loopBegin):
    ld1     {v1.16b}, [x0], #16     // v1.b[0] = a[i] to v1.b[15] = a[i+15]
    ld1     {v2.16b}, [x1], #16     // v2.b[0] = b[i] to v2.b[15] = b[i+15]
    smull   v3.8h, v1.8b, v2.8b     // v3.h[0] = a[i] * b[i] to
                                    //   v3.h[7] = a[i+7] * b[i+7]
    smull2  v4.8h, v1.16b, v2.16b   // v4.h[0] = a[i+8] * b[i+8] to
                                    //   v4.h[7] = a[i+15] * b[i+15]
    sadalp  v0.4s, v3.8h            // v0.s[0] += (int32)(v3.h[0] + v3.h[1]) to
                                    //   v0.s[3] += (int32)(v3.h[6] + v3.h[7])
    sadalp  v0.4s, v4.8h            // v0.s[0] += (int32)(v4.h[0] + v4.h[1]) to
                                    //   v0.s[3] += (int32)(v4.h[6] + v4.h[7])
    subs    x2, x2, #16
    b.ne    LABEL(loopBegin)
    addv    s0, v0.4s               // s0 = v0.s[0] + ... + v0.s[3]
    fmov    w0, s0
    ret
    FUNC_SIZE(SYM(dot_i8))

    .globl      SYM(dot_i8_2acc)
    .p2align    2
    FUNC_TYPE(SYM(dot_i8_2acc))
SYM(dot_i8_2acc):
    movi    v0.2d, #0               // v0.4s = 0
    movi    v5.2d, #0               // v5.4s = 0
LABEL(loopBegin_2acc):
    ld1     {v1.16b}, [x0], #16     // v1.b[0] = a[i] to v1.b[15] = a[i+15]
    ld1     {v2.16b}, [x1], #16     // v2.b[0] = b[i] to v2.b[15] = b[i+15]
    smull   v3.8h, v1.8b, v2.8b     // v3.h[0] = a[i] * b[i] to
                                    //   v3.h[7] = a[i+7] * b[i+7]
    smull2  v4.8h, v1.16b, v2.16b   // v4.h[0] = a[i+8] * b[i+8] to
                                    //   v4.h[7] = a[i+15] * b[i+15]
    sadalp  v0.4s, v3.8h            // v0.s[0] += (int32)(v3.h[0] + v3.h[1]) to
                                    //   v0.s[3] += (int32)(v3.h[6] + v3.h[7])
    sadalp  v5.4s, v4.8h            // v5.s[0] += (int32)(v4.h[0] + v4.h[1]) to
                                    //   v5.s[3] += (int32)(v4.h[6] + v4.h[7])
    subs    x2, x2, #16
    b.ne    LABEL(loopBegin_2acc)
    add     v0.4s, v0.4s, v5.4s     // v0.s[0] += v5.s[0] to v0.s[3] += v5.s[3]
    addv    s0, v0.4s               // s0 = v0.s[0] + ... + v0.s[3]
    fmov    w0, s0
    ret
    FUNC_SIZE(SYM(dot_i8_2acc))

    .globl      SYM(dot_i8_sdot)
    .p2align    2
    FUNC_TYPE(SYM(dot_i8_sdot))
SYM(dot_i8_sdot):
    movi    v0.2d, #0               // v0.4s = 0
LABEL(loopBegin_sdot):
    ld1     {v1.16b}, [x0], #16     // v1.b[0] = a[i] to v1.b[15] = a[i+15]
    ld1     {v2.16b}, [x1], #16     // v2.b[0] = b[i] to v2.b[15] = b[i+15]
    sdot    v0.4s, v1.16b, v2.16b   // v0.s[0] += v1.b[0] * v2.b[0] +
                                    //  v1.b[1] * v2.b[1] + v1.b[2] * v2.b[2] +
                                    //  v1.b[3] * v2.b[3] ...
    subs    x2, x2, #16
    b.ne    LABEL(loopBegin_sdot)
    addv    s0, v0.4s               // s0 = v0.s[0] + ... + v0.s[3]
    fmov    w0, s0
    ret
    FUNC_SIZE(SYM(dot_i8_sdot))

    .globl      SYM(dot_i8_scalar)
    .p2align    2
    FUNC_TYPE(SYM(dot_i8_scalar))
SYM(dot_i8_scalar):
    mov     w5, #0
LABEL(loopBegin_scalar):
    ldrsb   w3, [x0], #1
    ldrsb   w4, [x1], #1
    madd    w5, w3, w4, w5
    subs    x2, x2, #1
    b.ne    LABEL(loopBegin_scalar)
    mov     w0, w5
    ret
    FUNC_SIZE(SYM(dot_i8_scalar))

STACK_NOTE
