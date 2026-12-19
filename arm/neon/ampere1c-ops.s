add x0, x1, x2
add x0, x1, x2, lsl #2
add x0, x1, x2, lsl #12
add x0, x1, w2, sxtw
adds x0, x1, x2
and x0, x1, x2
lsl x0, x1, #3
mov x0, #1234
movk x0, #1, lsl #16
csel x0, x1, x2, eq
cmp x0, x1
mul x0, x1, x2
madd x0, x1, x2, x3
smulh x0, x1, x2
sdiv w0, w1, w2
sdiv x0, x1, x2
clz x0, x1
abs x0, x1
smax x0, x1, x2
cnt x0, x1
b.eq lbl
cbz x0, lbl
bl lbl
ret
ldr x0, [x1]
ldr x0, [x1, x2, lsl #3]
ldr x0, [x1], #8
ldp x0, x1, [x2]
str x0, [x1]
stp x0, x1, [x2]
ldr q0, [x1]
ldp q0, q1, [x1]
str q0, [x1]
ld1 {v0.4s}, [x1]
ld1r {v0.4s}, [x1]
ldar x0, [x1]
ldadd x0, x1, [x2]
fadd d0, d1, d2
fmul d0, d1, d2
fmadd d0, d1, d2, d3
fdiv s0, s1, s2
fdiv d0, d1, d2
fsqrt d0, d1
fcmp d0, d1
fcsel d0, d1, d2, eq
fcvtzs x0, d1
scvtf d0, x1
fmov d0, x0
fmov x0, d0
add v0.4s, v1.4s, v2.4s
mul v0.4s, v1.4s, v2.4s
mla v0.4s, v1.4s, v2.4s
fadd v0.4s, v1.4s, v2.4s
fmul v0.4s, v1.4s, v2.4s
fmla v0.4s, v1.4s, v2.4s
fmla v0.4s, v1.4s, v2.s[1]
fmla v0.2d, v1.2d, v2.2d
fmla v0.8h, v1.8h, v2.8h
fdiv v0.4s, v1.4s, v2.4s
faddp v0.4s, v1.4s, v2.4s
addv s0, v1.4s
fmaxv s0, v1.4s
sdot v0.4s, v1.16b, v2.16b
usdot v0.4s, v1.16b, v2.16b
smmla v0.4s, v1.16b, v2.16b
bfdot v0.4s, v1.8h, v2.8h
bfmmla v0.4s, v1.8h, v2.8h
bfcvtn v0.4h, v1.4s
fcvtn v0.4h, v1.4s
fcvtl v0.4s, v1.4h
smull v0.8h, v1.8b, v2.8b
sshr v0.4s, v1.4s, #3
tbl v0.16b, {v1.16b}, v2.16b
ext v0.16b, v1.16b, v2.16b, #4
dup v0.4s, w1
dup v0.4s, v1.s[0]
ins v0.s[1], w1
umov w0, v1.s[1]
zip1 v0.4s, v1.4s, v2.4s
aese v0.16b, v1.16b
pmull v0.1q, v1.1d, v2.1d
sha256h q0, q1, v2.4s
fadd z0.s, z1.s, z2.s
fmla z0.s, p0/m, z1.s, z2.s
fmul z0.s, z1.s, z2.s
sdot z0.s, z1.b, z2.b
bfdot z0.s, z1.h, z2.h
bfmmla z0.s, z1.h, z2.h
ld1w {z0.s}, p0/z, [x1]
st1w {z0.s}, p0, [x1]
whilelo p0.s, x0, x1
ptrue p0.s
faddv s0, p0, z1.s
uzp1 z0.s, z1.s, z2.s
luti2 z0.b, {z1.b}, z2[0]
fmlalb v0.8h, v1.16b, v2.16b
famax v0.4s, v1.4s, v2.4s
luti2 v0.16b, {v1.16b}, v2[0]
lbl:
