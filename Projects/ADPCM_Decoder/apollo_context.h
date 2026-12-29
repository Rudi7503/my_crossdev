#ifndef ADPCM_APOLLO_CONTEXT_H
#define ADPCM_APOLLO_CONTEXT_H

/* Ask ApolloOS to preserve the extended registers on task switches.
 * Call once per decoding task before its first ASM kernel. */
static inline void adpcm_enable_e_context(void) {
    __asm__ __volatile__("ori.w #0x0800,%%sr" ::: "cc", "memory");
}

#endif
