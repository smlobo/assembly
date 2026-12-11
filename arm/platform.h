#ifdef __APPLE__
#define SYM(name)       _##name         // C symbols leading _
#define PAGE(s)         s@PAGE
#define PAGEOFF(s)      s@PAGEOFF
#define TEXT_SECTION    __TEXT,__text
#define DATA_SECTION    __DATA,__data
#else
#define SYM(name)  name
#define PAGE(s)         s
#define PAGEOFF(s)      :lo12:s
#define TEXT_SECTION    .text
#define DATA_SECTION    .data
#endif
