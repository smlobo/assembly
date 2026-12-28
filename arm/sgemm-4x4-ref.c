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

#include <stdint.h>

void sgemm_4x4(const float* ap, const float* b, float* c, uint64_t K, 
               uint64_t ldb, uint64_t ldc) {

    // Outer product K times for 4 ap cols, and 4 b rows
    float a0, a1, a2, a3;
    float b0, b1, b2, b3;
    float c00 = 0.0, c01 = 0.0, c02 = 0.0, c03 = 0.0;
    float c10 = 0.0, c11 = 0.0, c12 = 0.0, c13 = 0.0;
    float c20 = 0.0, c21 = 0.0, c22 = 0.0, c23 = 0.0;
    float c30 = 0.0, c31 = 0.0, c32 = 0.0, c33 = 0.0;

    // load initial values
    c00 = c[ldc*0+0];
    c01 = c[ldc*0+1];
    c02 = c[ldc*0+2];
    c03 = c[ldc*0+3];
    c10 = c[ldc*1+0];
    c11 = c[ldc*1+1];
    c12 = c[ldc*1+2];
    c13 = c[ldc*1+3];
    c20 = c[ldc*2+0];
    c21 = c[ldc*2+1];
    c22 = c[ldc*2+2];
    c23 = c[ldc*2+3];
    c30 = c[ldc*3+0];
    c31 = c[ldc*3+1];
    c32 = c[ldc*3+2];
    c33 = c[ldc*3+3];

    for (uint64_t i = 0; i < K; i++) {
        // load 4 floats from ap
        a0 = ap[4*i+0];
        a1 = ap[4*i+1];
        a2 = ap[4*i+2];
        a3 = ap[4*i+3];

        // load 4 floats from b
        b0 = b[ldb*i+0];
        b1 = b[ldb*i+1];
        b2 = b[ldb*i+2];
        b3 = b[ldb*i+3];

        c00 += a0 * b0;
        c01 += a0 * b1;
        c02 += a0 * b2;
        c03 += a0 * b3;
        c10 += a1 * b0;
        c11 += a1 * b1;
        c12 += a1 * b2;
        c13 += a1 * b3;
        c20 += a2 * b0;
        c21 += a2 * b1;
        c22 += a2 * b2;
        c23 += a2 * b3;
        c30 += a3 * b0;
        c31 += a3 * b1;
        c32 += a3 * b2;
        c33 += a3 * b3;
    }

    // store results
    c[ldc*0+0] = c00;
    c[ldc*0+1] = c01;
    c[ldc*0+2] = c02;
    c[ldc*0+3] = c03;
    c[ldc*1+0] = c10;
    c[ldc*1+1] = c11;
    c[ldc*1+2] = c12;
    c[ldc*1+3] = c13;
    c[ldc*2+0] = c20;
    c[ldc*2+1] = c21;
    c[ldc*2+2] = c22;
    c[ldc*2+3] = c23;
    c[ldc*3+0] = c30;
    c[ldc*3+1] = c31;
    c[ldc*3+2] = c32;
    c[ldc*3+3] = c33;
}
