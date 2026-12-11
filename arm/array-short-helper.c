#include <stdio.h>

short get(unsigned);
void put(unsigned, short);

int main() {
    printf("get(0) : %d\n", get(0));
    printf("get(1) : %d\n", get(1));
    printf("get(3) : %d\n", get(3));
    printf("put(1, 200)\n");
    put(1, 200);
    printf("new get(1) : %d\n", get(1));
}
