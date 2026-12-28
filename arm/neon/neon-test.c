// Test harness for the NEON exercises. Build one exercise at a time:
//   ./run.sh 7        (same as: cc -I.. -DEX=7 neon-test.c ex07-*.S && ./a.out)
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

#ifndef EX
#error "build with -DEX=<exercise number>"
#endif

static int fails = 0;

static void checkf(const char* what, double got, double exp, double tol) {
    double err = fabs(got - exp);
    double lim = tol * fmax(1.0, fabs(exp));
    if (!(err <= lim)) {
        printf("FAIL %-28s got %.9g  expected %.9g\n", what, got, exp);
        fails++;
    }
}

static void checki(const char* what, long long got, long long exp) {
    if (got != exp) {
        printf("FAIL %-28s got %lld  expected %lld\n", what, got, exp);
        fails++;
    }
}

static uint32_t rng = 12345;
static float frand(void) {            // uniform in [-1, 1)
    rng = rng * 1664525u + 1013904223u;
    return (float)((int32_t)rng >> 8) / 8388608.0f;
}
static void fill(float* p, size_t n) { for (size_t i = 0; i < n; i++) p[i] = frand(); }
static void fill_i8(int8_t* p, size_t n) {
    for (size_t i = 0; i < n; i++) { rng = rng * 1664525u + 1013904223u; p[i] = (int8_t)(rng >> 24); }
}

static double now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

static volatile float sink;

// ---------------------------------------------------------------- Part A: scalar FP
#if EX == 1
float fadd_s(float a, float b);
double fadd_d(double a, double b);
static void run(void) {
    checkf("fadd_s(1.5, 2.25)", fadd_s(1.5f, 2.25f), 3.75, 0);
    checkf("fadd_s(-1, 1e-8)", fadd_s(-1.0f, 1e-8f), -1.0f + 1e-8f, 0);
    checkf("fadd_d(0.1, 0.2)", fadd_d(0.1, 0.2), 0.1 + 0.2, 0);
}
#elif EX == 2
double fma_d(double a, double b, double c);
static void run(void) {
    checkf("fma_d(2, 3, 4)", fma_d(2, 3, 4), 10, 0);
    double a = 1.0 + 0x1p-30, b = 1.0 - 0x1p-30, c = -1.0;
    volatile double p = a * b;        // rounded product: exactly 1.0
    double unfused = p + c;
    double fused = fma_d(a, b, c);
    printf("a*b+c unfused = %g, fused = %g (exact -2^-60 = %g)\n", unfused, fused, -0x1p-60);
    checkf("fma_d one rounding", fused, -0x1p-60, 0);
}
#elif EX == 3
float lerp(float a, float b, float t);
static void run(void) {
    checkf("lerp(0, 10, 0.25)", lerp(0, 10, 0.25f), 2.5, 1e-6);
    checkf("lerp(-2, 2, 0.5)", lerp(-2, 2, 0.5f), 0, 1e-6);
    checkf("lerp(3, 7, 1)", lerp(3, 7, 1), 7, 1e-6);
}
#elif EX == 4
int32_t round_to_int(float x);
int32_t trunc_to_int(float x);
float int_to_float(int32_t x);
double float_to_double(float x);
static void run(void) {
    checki("round_to_int(2.5)", round_to_int(2.5f), 2);   // ties to even
    checki("round_to_int(3.5)", round_to_int(3.5f), 4);
    checki("round_to_int(-2.5)", round_to_int(-2.5f), -2);
    checki("round_to_int(1.7)", round_to_int(1.7f), 2);
    checki("trunc_to_int(1.7)", trunc_to_int(1.7f), 1);
    checki("trunc_to_int(-1.7)", trunc_to_int(-1.7f), -1);
    checki("trunc_to_int(1e20) saturates", trunc_to_int(1e20f), INT32_MAX);
    checkf("int_to_float(-7)", int_to_float(-7), -7, 0);
    checkf("float_to_double(0.1f)", float_to_double(0.1f), (double)0.1f, 0);
}
#elif EX == 5
float relu(float x);
float clamp(float x, float lo, float hi);
static void run(void) {
    checkf("relu(-3)", relu(-3), 0, 0);
    checkf("relu(2.5)", relu(2.5f), 2.5, 0);
    checkf("clamp(5, 0, 1)", clamp(5, 0, 1), 1, 0);
    checkf("clamp(-5, 0, 1)", clamp(-5, 0, 1), 0, 0);
    checkf("clamp(0.3, 0, 1)", clamp(0.3f, 0, 1), 0.3f, 0);
    checkf("clamp(NaN, 0, 1) -> bound", clamp(NAN, 0, 1), 0, 0);   // fmaxnm ignores the NaN
}
#elif EX == 6
float sum_f32(const float* p, size_t n);
static void run(void) {
    float a[37];
    fill(a, 37);
    checkf("sum_f32 n=0", sum_f32(a, 0), 0, 0);
    for (size_t n = 1; n <= 37; n += 6) {
        float ref = 0;
        for (size_t i = 0; i < n; i++) ref += a[i];
        checkf("sum_f32", sum_f32(a, n), ref, 0);
    }
}

// ---------------------------------------------------------------- Part B: NEON basics
#elif EX == 7
void add4(float* c, const float* a, const float* b);
static void run(void) {
    float a[4] = {1, 2, 3, 4}, b[4] = {10, 20, 30, 40}, c[5] = {0, 0, 0, 0, 99};
    add4(c, a, b);
    for (int i = 0; i < 4; i++) checkf("add4", c[i], a[i] + b[i], 0);
    checkf("add4 wrote past c[3]", c[4], 99, 0);
}
#elif EX == 8 || EX == 9
void saxpy(float* y, const float* x, float a, size_t n);
static void run(void) {
    float x[64], y[64 + 1], ref[64];
    size_t step = (EX == 8) ? 4 : 1;               // ex 8: n % 4 == 0; ex 9: any n
    for (size_t n = 0; n <= 63; n += step) {
        fill(x, n); fill(y, n); y[n] = 99;
        for (size_t i = 0; i < n; i++) ref[i] = y[i] + 1.5f * x[i];
        saxpy(y, x, 1.5f, n);
        for (size_t i = 0; i < n; i++) checkf("saxpy", y[i], ref[i], 1e-6);
        checkf("saxpy wrote past y[n-1]", y[n], 99, 0);
    }
}
#elif EX == 10 || EX == 11
float sum_vec(const float* p, size_t n);
static void run(void) {
    enum { N = 4096 };
    static float a[N];
    fill(a, N);
    size_t step = (EX == 10) ? 4 : 16;
    for (size_t n = step; n <= 256; n += step) {
        double ref = 0;
        for (size_t i = 0; i < n; i++) ref += a[i];
        checkf("sum_vec", sum_vec(a, n), ref, 1e-5);
    }
    int reps = 200000;
    double t0 = now_ns();
    for (int r = 0; r < reps; r++) sink = sum_vec(a, N);
    double ns = (now_ns() - t0) / reps;
    printf("sum_vec n=%d: %.0f ns/call, %.2f elements/ns\n", N, ns, N / ns);
}
#elif EX == 12
float dot(const float* a, const float* b, size_t n);
static void run(void) {
    float a[128], b[128];
    fill(a, 128); fill(b, 128);
    for (size_t n = 4; n <= 128; n += 4) {
        double ref = 0;
        for (size_t i = 0; i < n; i++) ref += (double)a[i] * b[i];
        checkf("dot", dot(a, b, n), ref, 1e-5);
    }
}
#elif EX == 13
float max_vec(const float* p, size_t n);
void relu_vec(float* p, size_t n);
static void run(void) {
    float a[64];
    for (size_t n = 4; n <= 64; n += 4) {
        fill(a, n);
        float ref = a[0];
        for (size_t i = 1; i < n; i++) ref = fmaxf(ref, a[i]);
        checkf("max_vec", max_vec(a, n), ref, 0);
    }
    fill(a, 64);
    float r[64];
    for (int i = 0; i < 64; i++) r[i] = a[i] > 0 ? a[i] : 0;
    relu_vec(a, 64);
    for (int i = 0; i < 64; i++) checkf("relu_vec", a[i], r[i], 0);
}
#elif EX == 14
void where_gt0(float* out, const float* cond, const float* a, const float* b, size_t n);
static void run(void) {
    float c[32], a[32], b[32], o[32];
    fill(c, 32); fill(a, 32); fill(b, 32);
    c[0] = 0.0f; c[1] = -0.0f;                      // 0 is not > 0
    where_gt0(o, c, a, b, 32);
    for (int i = 0; i < 32; i++) checkf("where_gt0", o[i], c[i] > 0 ? a[i] : b[i], 0);
}

// ---------------------------------------------------------------- Part C: data movement
#elif EX == 15
void transpose4x4(float* m);
void transpose4x4_zip(float* m);
static void run(void) {
    float m[16], m_zip[16], m_ld4[16], r[16];
    for (int i = 0; i < 16; i++) {
        m[i] = (float)i;
        m_zip[i] = (float)i;
        m_ld4[i] = (float)i;
    }
    for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) r[j * 4 + i] = m[i * 4 + j];
    transpose4x4(m);
    transpose4x4_zip(m_zip);
    transpose4x4_zip(m_ld4);
    for (int i = 0; i < 16; i++) {
        checkf("transpose4x4", m[i], r[i], 0);
        checkf("transpose4x4_zip", m_zip[i], r[i], 0);
        checkf("transpose4x4_ld4", m_ld4[i], r[i], 0);
    }
}
#elif EX == 16
void cmul(float* out, const float* a, const float* b, size_t n);   // n complex numbers
static void run(void) {
    float a[64], b[64], o[64];
    fill(a, 64); fill(b, 64);
    cmul(o, a, b, 32);
    for (int k = 0; k < 32; k++) {
        float ar = a[2*k], ai = a[2*k+1], br = b[2*k], bi = b[2*k+1];
        checkf("cmul real", o[2*k], ar * br - ai * bi, 1e-6);
        checkf("cmul imag", o[2*k+1], ar * bi + ai * br, 1e-6);
    }
}

// ---------------------------------------------------------------- Part D: integer / quantized
#elif EX == 17
int32_t dot_i8(const int8_t* a, const int8_t* b, size_t n);
int32_t dot_i8_2acc(const int8_t* a, const int8_t* b, size_t n);
int32_t dot_i8_sdot(const int8_t* a, const int8_t* b, size_t n);
int32_t dot_i8_scalar(const int8_t* a, const int8_t* b, size_t n);
static void run(void) {
    enum { N = 4096 };
    static int8_t a[N], b[N];
    fill_i8(a, N); fill_i8(b, N);
    memset(a, -128, 32); memset(b, -128, 32);      // worst case: (-128)*(-128) = 16384
    for (size_t n = 16; n <= N; n *= 2) {
        int32_t ref = 0;
        for (size_t i = 0; i < n; i++) ref += a[i] * b[i];
        checki("dot_i8", dot_i8(a, b, n), ref);
        checki("dot_i8_2acc", dot_i8_2acc(a, b, n), ref);
        checki("dot_i8_sdot", dot_i8_sdot(a, b, n), ref);
        checki("dot_i8_scalar", dot_i8_scalar(a, b, n), ref);
    }
    int reps = 200000;
    double t0 = now_ns();
    for (int r = 0; r < reps; r++) sink = (float)dot_i8(a, b, N);
    double t1 = now_ns();
    for (int r = 0; r < reps; r++) sink = (float)dot_i8_sdot(a, b, N);
    double t2 = now_ns();
    for (int r = 0; r < reps; r++) sink = (float)dot_i8_2acc(a, b, N);
    double t3 = now_ns();
    for (int r = 0; r < reps; r++) sink = (float)dot_i8_scalar(a, b, N);
    double t4 = now_ns();
    printf("n=%d  smull/sadalp: %.0f ns   sdot: %.0f ns\n", N,
        (t1 - t0) / reps, (t2 - t1) / reps);
    printf("  smull/sadalp, 2 accumulators: %.0f ns   scalar: %.0f ns\n",
        (t3 - t2) / reps, (t4 - t3) / reps);
}
#elif EX == 18
void dequant_i8(float* out, const int8_t* in, float scale, size_t n);
static void run(void) {
    int8_t q[64];
    float o[64 + 1];
    fill_i8(q, 64);
    q[0] = -128; q[1] = 127;
    o[64] = 99;
    dequant_i8(o, q, 0.05f, 64);
    for (int i = 0; i < 64; i++) checkf("dequant_i8", o[i], q[i] * 0.05f, 1e-6);
    checkf("dequant wrote past out[n-1]", o[64], 99, 0);
}
#elif EX == 19
void rmsnorm(float* out, const float* x, const float* w, size_t n, float eps);
static void run(void) {
    float x[128], w[128], o[128];
    fill(x, 128); fill(w, 128);
    for (size_t n = 4; n <= 128; n += 4) {
        double ss = 0;
        for (size_t i = 0; i < n; i++) ss += (double)x[i] * x[i];
        double inv = 1.0 / sqrt(ss / n + 1e-6);
        rmsnorm(o, x, w, n, 1e-6f);
        for (size_t i = 0; i < n; i++) checkf("rmsnorm", o[i], x[i] * inv * w[i], 1e-5);
    }
}

// ---------------------------------------------------------------- Part E: capstone
#elif EX == 20
void sgemm_8x8(const float* ap, const float* b, float* c, uint64_t K, uint64_t ldb, uint64_t ldc);
void sgemm_8x8_wideld(const float* ap, const float* b, float* c, uint64_t K, uint64_t ldb, uint64_t ldc);
static void run(void) {
    enum { M = 8, K = 256, LD = 64 };
    static float a[M * K], ap[K * 8], b[K * LD], c[M * LD], ref[M * LD];
    fill(a, M * K); fill(b, K * LD); fill(c, M * LD);
    memcpy(ref, c, sizeof c);
    for (int k = 0; k < K; k++)                    // pack: 8 rows of column k side by side
        for (int r = 0; r < 8; r++) ap[k * 8 + r] = a[r * K + k];
    int j0 = 16;                                   // C[0..7][16..23]
    for (int i = 0; i < 8; i++)
        for (int j = j0; j < j0 + 8; j++) {
            double s = ref[i * LD + j];
            for (int k = 0; k < K; k++) s += (double)a[i * K + k] * b[k * LD + j];
            ref[i * LD + j] = (float)s;
        }
    sgemm_8x8(ap, b + j0, c + j0, K, LD, LD);
    for (int i = 0; i < M * LD; i++) checkf("sgemm_8x8", c[i], ref[i], 1e-4);
    fill(c, M * LD);
    memcpy(ref, c, sizeof c);
    for (int i = 0; i < 8; i++)
        for (int j = j0; j < j0 + 8; j++) {
            double s = ref[i * LD + j];
            for (int k = 0; k < K; k++) s += (double)a[i * K + k] * b[k * LD + j];
            ref[i * LD + j] = (float)s;
        }
    sgemm_8x8_wideld(ap, b + j0, c + j0, K, LD, LD);
    for (int i = 0; i < M * LD; i++) checkf("sgemm_8x8_wideld", c[i], ref[i], 1e-4);
    int reps = 200000;
    double t0 = now_ns();
    for (int r = 0; r < reps; r++) sgemm_8x8(ap, b + j0, c + j0, K, LD, LD);
    double ns = (now_ns() - t0) / reps;
    printf("sgemm_8x8 K=%d: %.0f ns/call, %.1f GFLOPS\n", K, ns, 2.0 * 8 * 8 * K / ns);
    reps = 200000;
    t0 = now_ns();
    for (int r = 0; r < reps; r++) sgemm_8x8_wideld(ap, b + j0, c + j0, K, LD, LD);
    ns = (now_ns() - t0) / reps;
    printf("sgemm_8x8_wideld K=%d: %.0f ns/call, %.1f GFLOPS\n", K, ns, 2.0 * 8 * 8 * K / ns);
}
#else
#error "no such exercise"
#endif

int main(void) {
    run();
    if (fails == 0) printf("ex%02d PASS\n", EX);
    else printf("ex%02d: %d failure(s)\n", EX, fails);
    return fails != 0;
}
