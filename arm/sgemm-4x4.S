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
//
// Accumulators v16..v19 hold C rows 0..3. Each k step:
//   v0 = A column k  (a0 a1 a2 a3)
//   v1 = B row k     (b0 b1 b2 b3)
//   row r += v1 * a_r              -> fmla v(16+r).4s, v1.4s, v0.s[r]
//
// Leaf function: uses only caller-saved registers (x0-x6, v0-v1, v16-v19),
// so no stack frame is needed. v8-v15 are avoided (callee-saved low halves).
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(sgemm_4x4)
    .p2align    2
    FUNC_TYPE(SYM(sgemm_4x4))
SYM(sgemm_4x4):
    lsl     x4, x4, #2              // ldb: floats -> bytes
    lsl     x5, x5, #2              // ldc: floats -> bytes

    // load the 4x4 C block (C += A*B)
    mov     x6, x2
    ldr     q16, [x6]
    add     x6, x6, x5
    ldr     q17, [x6]
    add     x6, x6, x5
    ldr     q18, [x6]
    add     x6, x6, x5
    ldr     q19, [x6]

    cbz     x3, LABEL(store)
LABEL(loop):
    ld1     {v0.4s}, [x0], #16      // A column k (packed), advance 16 bytes
    ld1     {v1.4s}, [x1], x4       // B row k, advance one B row
    fmla    v16.4s, v1.4s, v0.s[0]  // C row 0 += a0 * B row
    fmla    v17.4s, v1.4s, v0.s[1]  // C row 1 += a1 * B row
    fmla    v18.4s, v1.4s, v0.s[2]  // C row 2 += a2 * B row
    fmla    v19.4s, v1.4s, v0.s[3]  // C row 3 += a3 * B row
    subs    x3, x3, #1
    b.ne    LABEL(loop)

LABEL(store):
    str     q16, [x2]
    add     x2, x2, x5
    str     q17, [x2]
    add     x2, x2, x5
    str     q18, [x2]
    add     x2, x2, x5
    str     q19, [x2]
    ret
    FUNC_SIZE(SYM(sgemm_4x4))

STACK_NOTE
