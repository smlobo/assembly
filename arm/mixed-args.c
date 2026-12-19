#include <stdio.h>

typedef struct {
    int x;
    double y;
} mixed;

struct small {
    int p;
    int q;
    short r;
    short s;
};

typedef struct {
    float a[3];
    long b;
} big;

mixed modify_mixed(long x0, float s0, mixed x12, short x3[2], struct small x45, 
                   big x6, mixed stk0, int stk1) {

    mixed rs = x12;
    rs.x += x0;
    rs.y += s0;
    rs.x += x3[0];
    rs.x += x3[1];
    rs.x += x45.p;
    rs.x += x45.q;
    rs.x += x45.r;
    rs.x += x45.s;
    rs.y += x6.a[0];
    rs.y += x6.a[1];
    rs.y += x6.a[2];
    rs.y += x6.b;
    rs.x += stk0.x;
    rs.y += stk0.y;
    rs.x += stk1;
    return rs;
}

int main() {
    mixed x12 = {1, 1.0};
    short x3[2] = {2, 3};
    struct small x45 = {4, 3, 2, 1};
    big x6 = {{1.0, 2.0, 3.0}, 1};
    mixed stk0 = {2, 2.0};
    mixed answer = modify_mixed(10, 3.14, x12, x3, x45, x6, stk0, -10);
    printf("%d, %.2f\n", answer.x, answer.y);
    return 0;
}
