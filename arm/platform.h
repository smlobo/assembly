#ifdef __APPLE__
#define SYM(name)       _##name         // C symbols leading _
#define PAGE(s)         s@PAGE
#define PAGEOFF(s)      s@PAGEOFF
#define LABEL(name)     L##name         // L-prefixed labels dropped
#define FUNC_TYPE(name)
#define FUNC_SIZE(name)
#define TEXT_SECTION    __TEXT,__text
#define DATA_SECTION    __DATA,__data
#define RODATA_SECTION  __TEXT,__const
#define ROSTR_SECTION   __TEXT,__cstring
#define BSS_SECTION     __DATA,__bss
#define STACK_NOTE
#else
#define SYM(name)  name
#define PAGE(s)         s
#define PAGEOFF(s)      :lo12:s
#define LABEL(name)     .L##name        // .L-prefixed labels dropped
#define FUNC_TYPE(name) .type name, %function
#define FUNC_SIZE(name) .size name, . - name    // . = current address
#define TEXT_SECTION    .text
#define DATA_SECTION    .data
#define RODATA_SECTION  .rodata
#define ROSTR_SECTION   .rodata.str1.1,"aMS",@progbits,1 // mergeable C strings
#define BSS_SECTION     .bss
#define STACK_NOTE      .section .note.GNU-stack,"",@progbits // non-exe stack
#endif
