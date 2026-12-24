// ex15-transpose
// C signature: void transpose4x4(float* m);   // in place, row-major

// trn[12] steps:

// Initial:
// v0: a0 a1 a2 a3
// v1: b0 b1 b2 b3
// v2: c0 c1 c2 c3
// v3: d0 d1 d2 d3

// After trn[12] .4s
// v4: a0 b0 a2 b2
// v5: a1 b1 a3 b3
// v6: c0 d0 c2 d2
// v7: c1 d1 c3 d3

// After trn[12] .2d
// v0: a0 b0 c0 d0
// v1: a1 b1 c1 d1
// v2: a2 b2 c2 d2
// v3: a3 b3 c3 d3

#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(transpose4x4)
    .p2align    2
    FUNC_TYPE(SYM(transpose4x4))
SYM(transpose4x4):
    ld1     {v0.4s-v3.4s}, [x0]
    trn1    v4.4s, v0.4s, v1.4s
    trn2    v5.4s, v0.4s, v1.4s
    trn1    v6.4s, v2.4s, v3.4s
    trn2    v7.4s, v2.4s, v3.4s
    trn1    v0.2d, v4.2d, v6.2d
    trn2    v2.2d, v4.2d, v6.2d
    trn1    v1.2d, v5.2d, v7.2d
    trn2    v3.2d, v5.2d, v7.2d
    st1     {v0.4s-v3.4s}, [x0]
    ret
    FUNC_SIZE(SYM(transpose4x4))

// zip[12] steps:

// Initial:
// v0: a0 a1 a2 a3
// v1: b0 b1 b2 b3
// v2: c0 c1 c2 c3
// v3: d0 d1 d2 d3

// After zip[12] .4s
// v4: a0 b0 a1 b1
// v5: a2 b2 a3 b3
// v6: c0 d0 c1 d1
// v7: c2 d2 c3 d3

// After zip[12] .2d
// v0: a0 b0 c0 d0
// v1: a1 b1 c1 d1
// v2: a2 b2 c2 d2
// v3: a3 b3 c3 d3

    .globl      SYM(transpose4x4_zip)
    .p2align    2
    FUNC_TYPE(SYM(transpose4x4_zip))
SYM(transpose4x4_zip):
    ld1     {v0.4s-v3.4s}, [x0]
    zip1    v4.4s, v0.4s, v1.4s
    zip2    v5.4s, v0.4s, v1.4s
    zip1    v6.4s, v2.4s, v3.4s
    zip2    v7.4s, v2.4s, v3.4s
    zip1    v0.2d, v4.2d, v6.2d
    zip2    v1.2d, v4.2d, v6.2d
    zip1    v2.2d, v5.2d, v7.2d
    zip2    v3.2d, v5.2d, v7.2d
    st1     {v0.4s-v3.4s}, [x0]
    ret
    FUNC_SIZE(SYM(transpose4x4_zip))

// Could be slower despite no permute opcodes
    .globl      SYM(transpose4x4_ld4)
    .p2align    2
    FUNC_TYPE(SYM(transpose4x4_ld4))
SYM(transpose4x4_ld4):
    ld4     {v0.4s-v3.4s}, [x0]     // v0 = m[0],m[4],m[8],m[12] = col 0, ...
    st1     {v0.4s-v3.4s}, [x0]
    ret
    FUNC_SIZE(SYM(transpose4x4_ld4))

STACK_NOTE

