// Matmul experiments
// clang++ -O2 -std=c++20 -Wall -Wextra -Wpedantic  matmul-naive.cpp \
//   -o matmul-naive -ffast-math

#include <iostream>
#include <chrono>
#include <random>
#include <string>
#include <vector>

constexpr unsigned N = 1024;
unsigned T = 64;
std::default_random_engine engine;
constexpr float delta = 1e-3f;
constexpr unsigned EX = 2;

typedef void (*matmul_fptr)(const float*, const float*, float*);

void naive_matmul(const float* a, const float* b, float* c) {
    for (unsigned i = 0; i < N; i++) {
        for (unsigned j = 0; j < N; j++) {
            for (unsigned k = 0; k < N; k++) {
                c[i*N+j] += a[i*N+k] * b[k*N+j];
            }
        }
    }
}

void tiled_matmul(const float* a, const float* b, float* c) {
    for (unsigned ii = 0; ii < N; ii += T) {
        for (unsigned jj = 0; jj < N; jj += T) {
            for (unsigned kk = 0; kk < N; kk += T) {
                for (unsigned i = ii; i - ii < T; i++) {
                    for (unsigned j = jj; j - jj < T; j++) {
                        for (unsigned k = kk; k - kk < T; k++) {
                            c[i*N+j] += a[i*N+k] * b[k*N+j];
                        }
                    }
                }
            }
        }
    }
}

void semi_outer_matmul(const float* a, const float* b, float* c) {
    for (unsigned ii = 0; ii < N; ii += T) {
        for (unsigned jj = 0; jj < N; jj += T) {
            for (unsigned kk = 0; kk < N; kk += T) {
                for (unsigned i = ii; i - ii < T; i++) {
                    for (unsigned k = kk; k - kk < T; k++) {
                        for (unsigned j = jj; j - jj < T; j++) {
                            c[i*N+j] += a[i*N+k] * b[k*N+j];
                        }
                    }
                }
            }
        }
    }
}

void outer_matmul(const float* a, const float* b, float* c) {
    for (unsigned ii = 0; ii < N; ii += T) {
        for (unsigned jj = 0; jj < N; jj += T) {
            for (unsigned kk = 0; kk < N; kk += T) {
                for (unsigned k = kk; k - kk < T; k++) {
                    for (unsigned i = ii; i - ii < T; i++) {
                        for (unsigned j = jj; j - jj < T; j++) {
                            c[i*N+j] += a[i*N+k] * b[k*N+j];
                        }
                    }
                }
            }
        }
    }
}

// hoist + restrict
void noalias_souter_matmul(const float* __restrict a, const float* __restrict b,
                           float* __restrict c) {
    for (unsigned ii = 0; ii < N; ii += T) {
        for (unsigned jj = 0; jj < N; jj += T) {
            for (unsigned kk = 0; kk < N; kk += T) {
                for (unsigned i = ii; i - ii < T; i++) {
                    for (unsigned k = kk; k - kk < T; k++) {
                        float aik = a[i*N+k];
                        for (unsigned j = jj; j - jj < T; j++) {
                            c[i*N+j] += aik * b[k*N+j];
                        }
                    }
                }
            }
        }
    }
}

std::vector<float> generate_random_matrix() {
    std::uniform_real_distribution<float> dist(0.0f, 1.0f);
    std::vector<float> m(N*N);
    for (float& x : m) {
        x = dist(engine);
    }
    return m;
}

std::vector<float> generate_zero_matrix() {
    return std::vector<float>(N*N, 0.0f);
}

void verify(const float* a, const float* b, const float* c) {
    static const unsigned v = 100;
    std::uniform_int_distribution<unsigned> dist(0, N-1);    

    for (unsigned x = 0; x < v; x++) {
        unsigned i = dist(engine);
        unsigned j = dist(engine);
        float ref = 0.0f;
        for (unsigned k = 0; k < N; k++)
            ref += a[i*N+k] * b[k*N+j];
        if (std::abs(c[i*N+j] - ref) > delta) {
            std::cout << "verification failed for: " << i << ", " << j << "\n";
            return;
        }
    }
    // std::cout << "verification passed for: " << v << " samples\n";
}

void run_experiment(std::string s, matmul_fptr f, const float* a, 
                    const float* b) {
    std::vector<float> c = generate_zero_matrix();

    auto start = std::chrono::steady_clock::now();
    f(a, b, c.data());
    auto end = std::chrono::steady_clock::now();

    double secs = std::chrono::duration<double>(end - start).count();
    double gflops = 2.0 * N * N * N / secs / 1e9;

    std::cout << s << ":\n"
        << "  time:   " << secs << " s\n"
        << "  GFLOPS: " << gflops << "\n";

    verify(a, b, c.data());
}

int main() {
    // random seed
    engine.seed(static_cast<std::default_random_engine::result_type>(
        std::chrono::system_clock::now().time_since_epoch().count()));

    std::vector<float> a = generate_random_matrix();
    std::vector<float> b = generate_random_matrix();

    for (unsigned x = 0; x < EX; x++) {
        // 1.7 GFLOPS
        run_experiment("Naive", naive_matmul, a.data(), b.data());

        // tiled: k innermost causes dependency on the same c[i][j]
        T = 64;
        // 64*64 = 4KB; posible L1$ conflict due to few sets
        // 2.0 GFLOPS
        run_experiment("Tiled " + std::to_string(T), tiled_matmul, a.data(), 
            b.data());
        T = 8;
        // same code as 64, CPU OOO overlap; each chain 8 FMAs long
        // 5.1 GFLOPS
        run_experiment("Tiled " + std::to_string(T), tiled_matmul, a.data(), 
            b.data());

        // break inner loop dependence (c[i][j]) by moving k up 1 nesting level
        // 19.5 GFLOPS
        T = 64;
        run_experiment("Semi Outer Tiled " + std::to_string(T), 
            semi_outer_matmul, a.data(), b.data());

        // 19.5 GFLOPS
        T = 64;
        run_experiment("Outer Tiled " + std::to_string(T), outer_matmul, 
            a.data(), b.data());

        // try promise no aliasing (tiny impr) + hoisting (better impr)
        // 20.3 GFLOPS
        T = 64;
        run_experiment("No Alias + Hoist Semi-Outer Tiled " + std::to_string(T), 
            noalias_souter_matmul, a.data(), b.data());
    }
}
