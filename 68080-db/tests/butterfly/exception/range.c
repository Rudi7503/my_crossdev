/* Manual exception only. No timing or implicit hardware runs. */
#include <stdio.h>
#include <stdint.h>
#include "lifecycle.h"

typedef uint16_t Row[4];
typedef void (*Probe)(Row *);
extern void range_init(void);
extern void range0(Row *), range1(Row *), range2(Row *), range3(Row *);
static Row rows[6] __attribute__((aligned(16)));
static uint32_t seed;
static uint16_t next_word(void) {
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    return seed >> 16;
}

static unsigned long run(Probe probe, const char *op) {
    static const uint16_t edge[] = {0,1,2,0x7ffe,0x7fff,0x8000,0x8001,0xffff};
    unsigned long control = 0, butterfly = 0, cross = 0;
    seed = 0x68080113u;
    uart_puts("BEFORE;");
    uart_puts(op);
    uart_puts("\n");
    uart_flush();
    for (uint32_t n = 0; n < 266240u; ++n) {
        Row expected[2];
        for (unsigned i = 0; i < 4; ++i) {
            uint32_t a, b;
            if (n < 262144u) {
                uint16_t value = (uint16_t)((n >> 2) + i * 21845UL);
                uint16_t anchor = edge[((n & 2) << 1) + i];
                a = (n & 1) ? anchor : value;
                b = (n & 1) ? value : anchor;
            } else {
                a = next_word();
                b = next_word();
            }
            rows[0][i] = a;
            rows[1][i] = b;
            expected[0][i] = (uint16_t)(a + b);
            expected[1][i] = (uint16_t)(a - b);
            for (unsigned j = 0; j < 2; ++j)
                rows[2+j][i] = rows[4+j][i] = (uint16_t)~expected[j][i];
        }
        probe(rows);
        for (unsigned j = 0; j < 2; ++j)
            for (unsigned i = 0; i < 4; ++i) {
                uint16_t ref = expected[j][i], p = rows[2+j][i], f = rows[4+j][i];
                if ((p != ref || f != ref) && !control && !butterfly)
                    printf("FIRST n=%lu row=%u lane=%u C=%u P=%u F=%u\n",
                           (unsigned long)n,j,i,(unsigned)ref,(unsigned)p,(unsigned)f);
                control += p != ref;
                butterfly += f != ref;
                cross += p != f;
            }
    }
    unsigned long diff = control + butterfly + cross;
    printf("%s vectors=266240 control=%lu butterfly=%lu cross=%lu diff=%lu %s\n",
           op,control,butterfly,cross,diff,diff ? "FAIL" : "PASS");
    uart_puts(diff ? "FAIL\n" : "PASS\n");
    uart_flush();
    return diff;
}

int main(void) {
    TEST_START("BFLY-RANGE");
    range_init();
    unsigned long diff = run(range0,"FE098A1D");
    diff += run(range1,"FE4BA41D");
    diff += run(range2,"FE4D841D");
    diff += run(range3,"FE4DE41D");
    TEST_DONE("BFLY-RANGE");
    return diff ? 10 : 0;
}
