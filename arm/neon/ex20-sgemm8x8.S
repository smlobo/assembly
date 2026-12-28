// ex20-sgemm8x8.S: single precision general matrix multiply
// C signature:
// void sgemm_8x8(const float* ap, const float* b, float* c, uint64_t K, 
//   uint64_t ldb, uint64_t ldc);
// C[0..7][0..7] += A_strip × B_strip;  ap packed as 8 floats per k 
//   (column k of 8 rows)

// 4x4 fp32 outer-product micro-kernel: C[4x4] += A[4xK] * B[Kx4]
//
// void sgemm_4x4(const float* ap, const float* b, float* c,
//                uint64_t K, uint64_t ldb, uint64_t ldc);
//
//   x0  ap   packed A panel: ap[k*4 + r] = A[r][k]  (one column = 16 bytes)
//   x1  b    &B[0][0] of the 4-wide column panel, row stride ldb floats
//   x2  c    &C[0][0] of the 4x4 block, row stride ldc floats (row-major)
//   x3  K    depth (number of rank-1 updates)
//   x4  ldb  B row stride in floats
//   x5  ldc  C row stride in floats

#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(sgemm_4x4)
    .p2align    2
    FUNC_TYPE(SYM(sgemm_4x4))
SYM(sgemm_4x4):
    // offsets in bytes (from floats)
    lsl     x4, x4, #2
    lsl     x5, x5, #2

    // load 'c' values; row 0 -> v0, row 1 -> v1, ...
    mov     x6, x2
    ld1     {v0.4s}, [x2], x5
    ld1     {v1.4s}, [x2], x5
    ld1     {v2.4s}, [x2], x5
    ld1     {v3.4s}, [x2], x5

    // outer product; loop over K
LABEL(loop4x4):
    // load 4 floats from ap
    ld1     {v4.4s}, [x0], #16

    // load 4 floats from b
    ld1     {v5.4s}, [x1], x4

    fmla    v0.4s, v5.4s, v4.s[0]    // c00 - c03
    fmla    v1.4s, v5.4s, v4.s[1]    // c10 - c13
    fmla    v2.4s, v5.4s, v4.s[2]    // c20 - c23
    fmla    v3.4s, v5.4s, v4.s[3]    // c30 - c33

    subs    x3, x3, #1
    b.ne    LABEL(loop4x4)

    // store 'c' values; row 0 -> v0, row 1 -> v1, ...
    st1     {v0.4s}, [x6], x5
    st1     {v1.4s}, [x6], x5
    st1     {v2.4s}, [x6], x5
    st1     {v3.4s}, [x6], x5

    ret
    FUNC_SIZE(SYM(sgemm_4x4))

    .globl      SYM(sgemm_8x8)
    .p2align    2
    FUNC_TYPE(SYM(sgemm_8x8))
SYM(sgemm_8x8):
    // offsets in bytes (from floats)
    lsl     x4, x4, #2
    lsl     x5, x5, #2

    // upper 4 floats for b in x9
    add     x9, x1, #16

    // load 'c' values; row 0 col 0-3 -> v0, row 0 col 4-7 -> v1, ...
    mov     x6, x2
    add     x7, x2, #16
    ld1     {v0.4s}, [x2], x5
    ld1     {v1.4s}, [x7], x5
    ld1     {v2.4s}, [x2], x5
    ld1     {v3.4s}, [x7], x5
    ld1     {v4.4s}, [x2], x5
    ld1     {v5.4s}, [x7], x5
    ld1     {v6.4s}, [x2], x5
    ld1     {v7.4s}, [x7], x5
    ld1     {v16.4s}, [x2], x5
    ld1     {v17.4s}, [x7], x5
    ld1     {v18.4s}, [x2], x5
    ld1     {v19.4s}, [x7], x5
    ld1     {v20.4s}, [x2], x5
    ld1     {v21.4s}, [x7], x5
    ld1     {v22.4s}, [x2], x5
    ld1     {v23.4s}, [x7], x5

    // outer product; loop over K
LABEL(loop8x8):
    // load 8 floats from ap
    ld1     {v24.4s}, [x0], #16
    ld1     {v25.4s}, [x0], #16

    // load 8 floats from b
    ld1     {v26.4s}, [x1], x4
    ld1     {v27.4s}, [x9], x4

    fmla    v0.4s, v26.4s, v24.s[0]     // c00 - c03
    fmla    v1.4s, v27.4s, v24.s[0]     // c04 - c07
    fmla    v2.4s, v26.4s, v24.s[1]     // c10 - c13
    fmla    v3.4s, v27.4s, v24.s[1]     // c14 - c17
    fmla    v4.4s, v26.4s, v24.s[2]     // c20 - c23
    fmla    v5.4s, v27.4s, v24.s[2]     // c24 - c27
    fmla    v6.4s, v26.4s, v24.s[3]     // c30 - c33
    fmla    v7.4s, v27.4s, v24.s[3]     // c34 - c37
    fmla    v16.4s, v26.4s, v25.s[0]    // c40 - c43
    fmla    v17.4s, v27.4s, v25.s[0]    // c44 - c47
    fmla    v18.4s, v26.4s, v25.s[1]    // c50 - c53
    fmla    v19.4s, v27.4s, v25.s[1]    // c54 - c57
    fmla    v20.4s, v26.4s, v25.s[2]    // c60 - c63
    fmla    v21.4s, v27.4s, v25.s[2]    // c64 - c67
    fmla    v22.4s, v26.4s, v25.s[3]    // c70 - c73
    fmla    v23.4s, v27.4s, v25.s[3]    // c74 - c77

    subs    x3, x3, #1
    b.ne    LABEL(loop8x8)

    // store 'c' values; v0 -> row 0 col 0-3, v1 -> row 0 col 4-7, ...
    add     x7, x6, #16
    st1     {v0.4s}, [x6], x5
    st1     {v1.4s}, [x7], x5
    st1     {v2.4s}, [x6], x5
    st1     {v3.4s}, [x7], x5
    st1     {v4.4s}, [x6], x5
    st1     {v5.4s}, [x7], x5
    st1     {v6.4s}, [x6], x5
    st1     {v7.4s}, [x7], x5
    st1     {v16.4s}, [x6], x5
    st1     {v17.4s}, [x7], x5
    st1     {v18.4s}, [x6], x5
    st1     {v19.4s}, [x7], x5
    st1     {v20.4s}, [x6], x5
    st1     {v21.4s}, [x7], x5
    st1     {v22.4s}, [x6], x5
    st1     {v23.4s}, [x7], x5

    ret
    FUNC_SIZE(SYM(sgemm_8x8))

    .globl      SYM(sgemm_8x8_wideld)
    .p2align    2
    FUNC_TYPE(SYM(sgemm_8x8_wideld))
SYM(sgemm_8x8_wideld):
    // offsets in bytes (from floats)
    lsl     x4, x4, #2
    lsl     x5, x5, #2

    // load 'c' values; row 0 col 0-3 -> v0, row 0 col 4-7 -> v1, ...
    mov     x6, x2
    ld1     {v0.4s, v1.4s}, [x2], x5
    ld1     {v2.4s, v3.4s}, [x2], x5
    ld1     {v4.4s, v5.4s}, [x2], x5
    ld1     {v6.4s, v7.4s}, [x2], x5
    ld1     {v16.4s, v17.4s}, [x2], x5
    ld1     {v18.4s, v19.4s}, [x2], x5
    ld1     {v20.4s, v21.4s}, [x2], x5
    ld1     {v22.4s, v23.4s}, [x2], x5

    // outer product; loop over K
LABEL(loop8x8_wideld):
    // load 8 floats from ap
    ld1     {v24.4s, v25.4s}, [x0], #32

    // load 8 floats from b
    ld1     {v26.4s, v27.4s}, [x1], x4

    fmla    v0.4s, v26.4s, v24.s[0]     // c00 - c03
    fmla    v1.4s, v27.4s, v24.s[0]     // c04 - c07
    fmla    v2.4s, v26.4s, v24.s[1]     // c10 - c13
    fmla    v3.4s, v27.4s, v24.s[1]     // c14 - c17
    fmla    v4.4s, v26.4s, v24.s[2]     // c20 - c23
    fmla    v5.4s, v27.4s, v24.s[2]     // c24 - c27
    fmla    v6.4s, v26.4s, v24.s[3]     // c30 - c33
    fmla    v7.4s, v27.4s, v24.s[3]     // c34 - c37
    fmla    v16.4s, v26.4s, v25.s[0]    // c40 - c43
    fmla    v17.4s, v27.4s, v25.s[0]    // c44 - c47
    fmla    v18.4s, v26.4s, v25.s[1]    // c50 - c53
    fmla    v19.4s, v27.4s, v25.s[1]    // c54 - c57
    fmla    v20.4s, v26.4s, v25.s[2]    // c60 - c63
    fmla    v21.4s, v27.4s, v25.s[2]    // c64 - c67
    fmla    v22.4s, v26.4s, v25.s[3]    // c70 - c73
    fmla    v23.4s, v27.4s, v25.s[3]    // c74 - c77

    subs    x3, x3, #1
    b.ne    LABEL(loop8x8_wideld)

    // store 'c' values; v0 -> row 0 col 0-3, v1 -> row 0 col 4-7, ...
    st1     {v0.4s, v1.4s}, [x6], x5
    st1     {v2.4s, v3.4s}, [x6], x5
    st1     {v4.4s, v5.4s}, [x6], x5
    st1     {v6.4s, v7.4s}, [x6], x5
    st1     {v16.4s, v17.4s}, [x6], x5
    st1     {v18.4s, v19.4s}, [x6], x5
    st1     {v20.4s, v21.4s}, [x6], x5
    st1     {v22.4s, v23.4s}, [x6], x5

    ret
    FUNC_SIZE(SYM(sgemm_8x8_wideld))

STACK_NOTE
