# AArch64 FP → NEON exercises

Twenty small functions, each called from C and checked by `neon-test.c`.

## Workflow

```
cp template.S ex07-add4.S      # name must start with exNN-
# write the function
./run.sh 7                     # builds with -DEX=7, runs the tests, prints PASS/FAIL
```

When a test passes, look at what the compiler does for the same C code (`clang -O2 -S -o - foo.c`) and compare.

## Register cheat sheet

```
v0..v31 are 128-bit.  Their views:
  q0  = all 128 bits         d0 = low 64      s0 = low 32      h0 = low 16    b0 = low 8
  v0.4s = 4 × f32/i32        v0.2d = 2 × f64   v0.8h = 8 × 16-bit   v0.16b = 16 × 8-bit
  v0.2s / v0.4h / v0.8b = the low 64 bits only
  v0.s[2] = one lane (element)

AAPCS64 for FP/SIMD:
  args   v0..v7 (s0, d0, ... for scalars)     result  s0 / d0 / v0
  free   v0..v7, v16..v31                     callee-saved  low 64 bits of v8..v15
```

The main idea: scalar FP instructions (`fadd s0, s0, s1`) and vector instructions (`fadd v0.4s, v0.4s, v1.4s`) use **the same register file**. A scalar write zeroes the rest of the register.

---

## Part A — Scalar floating point

### 1. Add — `ex01-fadd.S`
```c
float  fadd_s(float a, float b);
double fadd_d(double a, double b);
```
**Learn:** `fadd` · the `s` and `d` views · float arguments arrive in `s0`, `s1` (not `x0`).
**Check yourself:** where would an `int` argument go if it were mixed in? (`mixed-args.S`)

### 2. Fused multiply-add — `ex02-fma.S`
```c
double fma_d(double a, double b, double c);   // a*b + c with ONE rounding
```
**Learn:** `fmadd d0, d0, d1, d2` (also `fmsub`, `fnmadd`).
**Notice:** the test prints a case where unfused `a*b + c` gives 0 and the fused one gives −2⁻⁶⁰. That is why `-ffp-contract` changes numerics, and why a compiler that fuses `mul+add` can change results.

### 3. Linear interpolation — `ex03-lerp.S`
```c
float lerp(float a, float b, float t);   // a + t*(b - a)
```
**Learn:** chaining `fsub` and `fmadd`. Two instructions.

### 4. Conversions — `ex04-convert.S`
```c
int32_t round_to_int(float x);    // round to nearest, ties to even: 2.5 -> 2, 3.5 -> 4
int32_t trunc_to_int(float x);    // C cast semantics: 1.7 -> 1, -1.7 -> -1
float   int_to_float(int32_t x);
double  float_to_double(float x);
```
**Learn:** `fcvtns` (nearest), `fcvtzs` (toward zero), `scvtf` / `ucvtf`, `fcvt d0, s0`.
**Notice:** out-of-range inputs **saturate** (`1e20 → INT32_MAX`); x86 `cvttss2si` returns 0x80000000 instead. The `w0` vs `x0` destination picks 32- vs 64-bit.

### 5. Compare and select — `ex05-select.S`
```c
float relu(float x);                     // x > 0 ? x : 0    — use fcmp + fcsel, no branch
float clamp(float x, float lo, float hi);
```
**Learn:** `fcmp s0, #0.0`, `fcsel s0, s0, s1, gt`, `fmov s1, wzr`, `fmaxnm` / `fminnm`.
**Notice:** `fmaxnm` returns the number when one input is NaN; `fmax` returns NaN. The test passes `clamp(NaN, 0, 1)`.
**Say it:** this is if-conversion: a data-dependent branch becomes a select, the scalar form of `torch.where`.

### 6. Scalar loop — `ex06-sum.S`
```c
float sum_f32(const float* p, size_t n);   // n may be 0
```
**Learn:** `ldr s1, [x0], #4` (post-increment), `movi d0, #0`, the `subs` / `b.ne` loop.
This is the baseline that Part B vectorizes.

---

## Part B — NEON arithmetic

### 7. Four at once — `ex07-add4.S`
```c
void add4(float* c, const float* a, const float* b);   // c[0..3] = a[0..3] + b[0..3]
```
**Learn:** `ldr q0, [x1]` or `ld1 {v0.4s}, [x1]`, `fadd v0.4s, v0.4s, v1.4s`, `str q0`.

### 8. SAXPY — `ex08-saxpy.S`
```c
void saxpy(float* y, const float* x, float a, size_t n);   // y += a*x, n % 4 == 0
```
**Learn:** `fmla v2.4s, v1.4s, v0.s[0]` (multiply by one lane, the same form as `sgemm-4x4.S`). Alternative: `dup v0.4s, v0.s[0]` once before the loop.

### 9. SAXPY, any n — `ex09-saxpy-tail.S`
Same signature as 8, but `n` is anything from 0 to 63.
**Learn:** a vector main loop over `n / 4` (`lsr`), then a scalar tail over `n & 3` (`and`, `fmadd s`).
**Say it:** this is the vector-body / remainder split that loop vectorizers (and Inductor's `Vectorized<float>` + tail) generate. SVE removes the tail with predication (`whilelt`).

### 10. Reduction — `ex10-sum-vec.S`
```c
float sum_vec(const float* p, size_t n);   // n % 4 == 0, n >= 4
```
**Learn:** accumulate in `v0.4s`, then reduce horizontally: `faddp v0.4s, v0.4s, v0.4s` then `faddp s0, v0.2s`.
**Notice:** the result differs from ex 6 in the last bits, because FP addition isn't associative. The test uses a tolerance; this is why `-ffast-math` (`reassoc`) is required for compilers to vectorize FP reductions.

### 11. Hide the latency — `ex11-sum-4acc.S`
Same as 10, but `n % 16 == 0`. Use **four** accumulators and `ld1 {v4.4s-v7.4s}, [x0], #64`.
**Measure:** compare the ns/call printed by `./run.sh 10` and `./run.sh 11`. My reference solutions on an M-series Mac: 911 ns vs 274 ns (3.3×).
**Say it:** one accumulator is a single dependency chain, limited to one `fadd` per FADD latency. N independent chains fill the pipes. Latency × number of pipes = how many accumulators you need. That is the same reason the 8×8 GEMM kernel beats the 4×4.

### 12. Dot product — `ex12-dot.S`
```c
float dot(const float* a, const float* b, size_t n);   // n % 4 == 0
```
**Learn:** vector-by-vector `fmla v0.4s, v1.4s, v2.4s` plus the reduction from ex 10. (Stretch: two accumulators.)

### 13. Max and ReLU — `ex13-max-relu.S`
```c
float max_vec(const float* p, size_t n);   // n % 4 == 0, n >= 4
void  relu_vec(float* p, size_t n);        // in place, n % 4 == 0
```
**Learn:** `fmax v.4s`, across-lanes `fmaxv s0, v0.4s` (there is `fmaxv` / `fminv` but no `faddv` for floats), `movi v1.4s, #0`.
**Notice:** `max_vec` is the first pass of softmax (subtract the max for stability).

### 14. Masks and bit-select — `ex14-where.S`
```c
void where_gt0(float* out, const float* cond, const float* a, const float* b, size_t n);
// out[i] = cond[i] > 0 ? a[i] : b[i],  n % 4 == 0
```
**Learn:** `fcmgt v0.4s, v0.4s, #0.0` gives all-ones / all-zeros lanes. `bsl v0.16b, v1.16b, v2.16b` picks bits from v1 where v0 is 1, v2 elsewhere (also `bit`, `bif`).
**Say it:** this is `torch.where` and the vector form of ex 5. Control flow becomes data flow through a mask.

---

## Part C — Data movement

### 15. 4×4 transpose — `ex15-transpose.S`
```c
void transpose4x4(float* m);   // in place, row-major
```
**Learn:** `ld1 {v0.4s-v3.4s}`, `trn1` / `trn2` on `.4s` (swap 32-bit pairs), then `trn1` / `trn2` on `.2d` (swap 64-bit halves). Eight permutes total. Also try it with `zip1` / `zip2`.
**Say it:** this is the in-register transpose that packing routines and layout changes (NCHW ↔ NHWC) use.

### 16. Complex multiply — `ex16-cmul.S`
```c
void cmul(float* out, const float* a, const float* b, size_t n);
// n complex numbers stored as [re, im, re, im, ...]; n % 4 == 0
```
**Learn:** `ld2 {v0.4s, v1.4s}, [x1], #32` de-interleaves (v0 = 4 reals, v1 = 4 imaginaries); `st2` re-interleaves. Use `fmul`, `fmla`, `fmls`.
**Notice:** structure loads turn array-of-structs into struct-of-arrays for free. `ld3` / `ld4` do the same for RGB / RGBA.

---

## Part D — Integer and quantized (llama.cpp territory)

### 17. int8 dot product — `ex17-dot-i8.S`
```c
int32_t dot_i8(const int8_t* a, const int8_t* b, size_t n);        // n % 16 == 0
int32_t dot_i8_sdot(const int8_t* a, const int8_t* b, size_t n);   // same, using sdot
```
**Learn (first version):**
- `smull v3.8h, v1.8b, v2.8b` / `smull2 … v1.16b, v2.16b` (widen 8×8 → 16)
- `sadalp v0.4s, v3.8h` (pairwise add and accumulate, 16 → 32)
- `addv s0, v0.4s`, `fmov w0, s0`

**Learn (second version):** `sdot v0.4s, v1.16b, v2.16b`: four 4-way int8 dot products into four int32 lanes, in one instruction (FEAT_DotProd; `run.sh` passes `-march=armv8.2-a+dotprod` on Linux).
**Measure:** the test times both. Reference: 433 ns vs 177 ns.
**Notice:** why can't you accumulate the products in 16 bits? (−128 × −128 = 16384; two of them overflow int16.) Q8_0 matmuls in llama.cpp are built on exactly `sdot` (and `smmla` with i8mm).

### 18. Dequantize — `ex18-dequant.S`
```c
void dequant_i8(float* out, const int8_t* in, float scale, size_t n);   // out = in * scale, n % 16 == 0
```
**Learn:** widening chains `sxtl` / `sxtl2` (8 → 16 → 32), then `scvtf v.4s` and `fmul … v0.s[0]`. One 16-byte load becomes four 4-float vectors and a 64-byte `st1 {v4.4s-v7.4s}`.
**Say it:** one byte in, four bytes out. That's why weight-only quantization helps memory-bound decode: you move fewer bytes and do the widening in registers.

### 19. RMSNorm — `ex19-rmsnorm.S`
```c
void rmsnorm(float* out, const float* x, const float* w, size_t n, float eps);
// out[i] = x[i] / sqrt(mean(x²) + eps) * w[i],  n % 4 == 0
```
**Learn:** two passes (sum of squares with `fmla`, then scale), mixing scalar and vector: `ucvtf s3, x3`, `fdiv`, `fsqrt`, `fmov s3, #1.0`, then a by-lane `fmul`.
Note that `eps` arrives in `s0` even though it is the 5th argument: integer and FP arguments are counted separately.
**Stretch:** replace `fsqrt` + `fdiv` with `frsqrte` plus one or two `frsqrts` Newton steps. How many steps until the test's 1e-5 tolerance passes?

---

## Part E — Capstone

### 20. 8×8 SGEMM micro-kernel — `ex20-sgemm8x8.S`
```c
void sgemm_8x8(const float* ap, const float* b, float* c, uint64_t K, uint64_t ldb, uint64_t ldc);
// C[0..7][0..7] += A_strip × B_strip;  ap packed as 8 floats per k (column k of 8 rows)
```
Start from `../sgemm-4x4.S`. Per k: `ld1 {v0.4s, v1.4s}` (8 A values), `ld1 {v2.4s, v3.4s}` (8 B values), then **16** `fmla`s into accumulators **v16–v31** (8 rows × 2 halves). Use `ldp` / `stp q` for the C rows.
**Measure:** GFLOPS is printed. Reference: about 87 GFLOPS on one M-series core.
**Say it:**
- 16 independent accumulators cover FMA latency × pipes.
- Each k loads 64 bytes for 128 FLOPs (2 FLOP/byte, vs 1 for the 4×4).
- v16–v31 avoids callee-saved v8–v15, so there's no save/restore.

Run `llvm-mca -mcpu=ampere1 ex20-sgemm8x8.S` (after preprocessing: `cc -E -I.. ex20-sgemm8x8.S`) to see the predicted throughput on Ampere's cores.

---

## Instruction index

| Group                   | Instructions                                                                |
| ----------------------- | --------------------------------------------------------------------------- |
| scalar arith            | `fadd fsub fmul fdiv fsqrt fmadd fmsub fnmadd fabs fneg`                    |
| scalar compare / select | `fcmp fccmp fcsel fmax fmin fmaxnm fminnm`                                  |
| conversion              | `fcvt fcvtns fcvtzs fcvtzu scvtf ucvtf fmov`                                |
| vector arith            | `fadd fmul fmla fmls` (vector and by-element), `fmax fmin fabs fneg`        |
| reduction               | `faddp fmaxv fminv fmaxnmv addv`                                            |
| compare / mask          | `fcmgt fcmge fcmeq cmgt bsl bit bif and orr`                                |
| constants / moves       | `movi dup ins mov umov fmov`                                                |
| load / store            | `ld1 st1 ld2 st2 ld3 ld4 ldp stp` (post-increment `[x0], #16` / `[x0], x4`) |
| permute                 | `trn1 trn2 zip1 zip2 uzp1 uzp2 ext tbl rev64`                               |
| integer / widening      | `smull smull2 umull sadalp saddlp sxtl sxtl2 uxtl xtn sqxtn sdot udot`      |

Reference: Arm A64 ISA ("Arm Architecture Reference Manual" chapter C7, or developer.arm.com/architectures/instruction-sets/intrinsics, which maps each NEON intrinsic to its instruction).
