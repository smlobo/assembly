// C[4x4] += A[4xK] * B[Kx4], A, B, C all row-major, nothing packed. K % 4 == 0.
// void sgemm_4x4_nopack(const float* a, const float* b, float* c,
//                       uint64_t K, uint64_t lda, uint64_t ldb, uint64_t ldc);
#include "platform.h"
    .section    TEXT_SECTION
    .globl      SYM(sgemm_4x4_nopack)
    .p2align    2
SYM(sgemm_4x4_nopack):
    lsl     x4, x4, #2              // lda bytes
    lsl     x5, x5, #2              // ldb bytes
    lsl     x6, x6, #2              // ldc bytes
    add     x8, x0, x4              // A row pointers
    add     x9, x8, x4
    add     x10, x9, x4
    mov     x7, x2                  // load C rows
    ldr     q16, [x7]
    add     x7, x7, x6
    ldr     q17, [x7]
    add     x7, x7, x6
    ldr     q18, [x7]
    add     x7, x7, x6
    ldr     q19, [x7]
    lsr     x3, x3, #2              // K/4 iterations
    cbz     x3, LABEL(store)
LABEL(loop):
    ld1     {v0.4s}, [x0], #16      // A[0][k..k+3]
    ld1     {v1.4s}, [x8], #16      // A[1][k..k+3]
    ld1     {v2.4s}, [x9], #16      // A[2][k..k+3]
    ld1     {v3.4s}, [x10], #16     // A[3][k..k+3]
    ld1     {v4.4s}, [x1], x5       // B[k+0][0..3]
    ld1     {v5.4s}, [x1], x5       // B[k+1]
    ld1     {v6.4s}, [x1], x5       // B[k+2]
    ld1     {v7.4s}, [x1], x5       // B[k+3]
    fmla    v16.4s, v4.4s, v0.s[0]  // k+0
    fmla    v17.4s, v4.4s, v1.s[0]
    fmla    v18.4s, v4.4s, v2.s[0]
    fmla    v19.4s, v4.4s, v3.s[0]
    fmla    v16.4s, v5.4s, v0.s[1]  // k+1
    fmla    v17.4s, v5.4s, v1.s[1]
    fmla    v18.4s, v5.4s, v2.s[1]
    fmla    v19.4s, v5.4s, v3.s[1]
    fmla    v16.4s, v6.4s, v0.s[2]  // k+2
    fmla    v17.4s, v6.4s, v1.s[2]
    fmla    v18.4s, v6.4s, v2.s[2]
    fmla    v19.4s, v6.4s, v3.s[2]
    fmla    v16.4s, v7.4s, v0.s[3]  // k+3
    fmla    v17.4s, v7.4s, v1.s[3]
    fmla    v18.4s, v7.4s, v2.s[3]
    fmla    v19.4s, v7.4s, v3.s[3]
    subs    x3, x3, #1
    b.ne    LABEL(loop)
LABEL(store):
    str     q16, [x2]
    add     x2, x2, x6
    str     q17, [x2]
    add     x2, x2, x6
    str     q18, [x2]
    add     x2, x2, x6
    str     q19, [x2]
    ret
