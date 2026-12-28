#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cmath>
#include <random>
#include <vector>
extern "C" void sgemm_4x4(const float* ap, const float* b, float* c,
                          uint64_t K, uint64_t ldb, uint64_t ldc);
constexpr unsigned N = 1024;
extern "C" void sgemm_4x4_nopack(const float*, const float*, float*, uint64_t, uint64_t, uint64_t, uint64_t);
void matmul_nopack(const float* a, const float* b, float* c) {
    for (unsigned i0 = 0; i0 < N; i0 += 4)
        for (unsigned j0 = 0; j0 < N; j0 += 4)
            sgemm_4x4_nopack(a + i0*N, b + j0, c + i0*N + j0, N, N, N, N);
}
template <unsigned KC> void matmul_nopack_kc(const float* a, const float* b, float* c) {
    for (unsigned k0 = 0; k0 < N; k0 += KC)
    for (unsigned i0 = 0; i0 < N; i0 += 4)
        for (unsigned j0 = 0; j0 < N; j0 += 4)
            sgemm_4x4_nopack(a + i0*N + k0, b + k0*N + j0, c + i0*N + j0, KC, N, N, N);
}

void matmul_4x4(const float* a, const float* b, float* c) {
    std::vector<float> ap(4 * N);
    for (unsigned i0 = 0; i0 < N; i0 += 4) {
        for (unsigned k = 0; k < N; k++)            // pack 4 rows of A, column by column
            for (unsigned r = 0; r < 4; r++)
                ap[k*4 + r] = a[(i0 + r)*N + k];
        for (unsigned j0 = 0; j0 < N; j0 += 4)
            sgemm_4x4(ap.data(), b + j0, c + i0*N + j0, N, N, N);
    }
}
// same, but K blocked so the B panel stays in L1
template <unsigned KC>
void matmul_4x4_kc(const float* a, const float* b, float* c) {
    std::vector<float> ap(4 * KC);
    for (unsigned k0 = 0; k0 < N; k0 += KC)
        for (unsigned i0 = 0; i0 < N; i0 += 4) {
            for (unsigned k = 0; k < KC; k++)
                for (unsigned r = 0; r < 4; r++)
                    ap[k*4 + r] = a[(i0 + r)*N + k0 + k];
            for (unsigned j0 = 0; j0 < N; j0 += 4)
                sgemm_4x4(ap.data(), b + k0*N + j0, c + i0*N + j0, KC, N, N);
        }
}
void run(const char* name, void (*f)(const float*, const float*, float*),
         const std::vector<float>& a, const std::vector<float>& b) {
    double best = 1e9; std::vector<float> c;
    for (int r = 0; r < 5; r++) {
        c.assign(N*N, 0.0f);
        auto s = std::chrono::steady_clock::now();
        f(a.data(), b.data(), c.data());
        best = std::min(best, std::chrono::duration<double>(std::chrono::steady_clock::now() - s).count());
    }
    int bad = 0;
    for (unsigned i = 0; i < N; i += 37) for (unsigned j = 0; j < N; j += 41) {
        float ref = 0; for (unsigned k = 0; k < N; k++) ref += a[i*N+k] * b[k*N+j];
        if (std::fabs(ref - c[i*N+j]) > 1e-3f * std::fabs(ref)) bad++;
    }
    std::printf("  %-20s %6.1f GFLOPS  %s\n", name, 2.0*N*N*N/best/1e9, bad ? "VERIFY FAILED" : "ok");
}
int main() {
    std::mt19937 rng(1); std::uniform_real_distribution<float> d(0, 1);
    std::vector<float> a(N*N), b(N*N); for (auto& x : a) x = d(rng); for (auto& x : b) x = d(rng);
    run("4x4 kernel", matmul_4x4, a, b);
    run("4x4 kernel, KC=128", matmul_4x4_kc<128>, a, b);
    run("no-pack 4x4", matmul_nopack, a, b);
    run("no-pack 4x4, KC=128", matmul_nopack_kc<128>, a, b);
}
