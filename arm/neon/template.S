// exNN: <what this function does>
// C signature: <copy from EXERCISES.md>
#include "platform.h"

    .section    TEXT_SECTION
    .globl      SYM(func_name)
    .p2align    2
    FUNC_TYPE(SYM(func_name))
SYM(func_name):
    // args: x0..x7 (pointers, ints), v0..v7 (s/d floats)
    // result: x0/w0 or s0/d0
    // free to clobber: x9-x15, v0-v7, v16-v31  (v8-v15 low halves are callee-saved)
    ret
    FUNC_SIZE(SYM(func_name))

STACK_NOTE
