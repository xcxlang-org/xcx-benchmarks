#ifndef XCX_BENCH_LOOP_BARRIER_H
#define XCX_BENCH_LOOP_BARRIER_H

#if !defined(__GNUC__) && !defined(__clang__)
#error "Loop barriers require GCC or Clang extended asm"
#endif

/* Make each updated value opaque without forcing a load/store or CPU fence. */
#define BENCH_KEEP_INT(value) __asm__ __volatile__("" : "+r"(value))

#if defined(__SSE2__)
#define BENCH_KEEP_FLOAT(value) __asm__ __volatile__("" : "+x"(value))
#elif defined(__aarch64__)
#define BENCH_KEEP_FLOAT(value) __asm__ __volatile__("" : "+w"(value))
#else
#error "Floating loop barriers require x86 with SSE2 or AArch64"
#endif

#endif
