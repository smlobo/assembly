// indexing into an array of shorts
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(get)
    .p2align    2
SYM(get):
    adrp    x8, PAGE(SYM(global_array))
    add     x8, x8, PAGEOFF(SYM(global_array))
    ldrsh   w0, [x8, w0, uxtw #1]
    ret

    .globl      SYM(put)
    .p2align    2
SYM(put):
    adrp    x8, PAGE(SYM(global_array))
    add     x8, x8, PAGEOFF(SYM(global_array))
    strh    w1, [x8, w0, uxtw #1]
    ret

    .section    DATA_SECTION
    .globl      SYM(global_array)
    .p2align    1
SYM(global_array):
    .short  10
    .short  -20
    .short  30
    .short  -40
