// ex19-rmsnorm
// C signature:
// void rmsnorm(float* out, const float* x, const float* w, size_t n, float eps);
// out[i] = x[i] / sqrt(mean(x²) + eps) * w[i],  n % 4 == 0

#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(rmsnorm)
    .p2align    2
    FUNC_TYPE(SYM(rmsnorm))
SYM(rmsnorm):
    // Loop 1 : accumulate x^2
    mov     x4, x1                  // cache x1
    mov     x5, x3                  // cache x3
    movi    v5.4s, #0               // v5.4s = 0
LABEL(loop1):
    ld1     {v1.4s}, [x1], #16
    fmla    v5.4s, v1.4s, v1.4s     // v5.4s += x[i]^2, x[i+1]^2, ...
    subs    x3, x3, #4
    b.ne    LABEL(loop1)
    faddp   v5.4s, v5.4s, v5.4s     // v5[s0+s1, s2+s3, s0+s1, s2+s3]
    faddp   s5, v5.2s               // s5 = v5.s[0] + v5.s[1]
    ucvtf   s6, x5                  // s6 = (float)n
    fdiv    s5, s5, s6              // s5 = mean(x^2)
    fadd    s5, s5, s0              // s5 = mean(x^2) + eps
    fmov    s7, #1.0
    fsqrt   s5, s5                  // s5 = sqrt(mean(x^2) + eps)
    fdiv    s5, s7, s5              // s5 = 1.0 / sqrt(mean(x^2) + eps)
LABEL(loop2):
    ld1     {v1.4s}, [x4], #16
    ld1     {v2.4s}, [x2], #16
    fmul    v1.4s, v1.4s, v2.4s     // v1.4s = x[i+(0-3)] * w[i+(0-3)]
    fmul    v1.4s, v1.4s, v5.s[0]   // v1.4s *= 1.0/sqrt(mean(x^2)+eps)
    st1     {v1.4s}, [x0], #16
    subs    x5, x5, #4
    b.ne    LABEL(loop2)
    ret
    FUNC_SIZE(SYM(rmsnorm))

STACK_NOTE
