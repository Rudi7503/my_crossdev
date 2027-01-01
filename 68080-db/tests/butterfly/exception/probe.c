/* Isolated exception. Never part of automatic runs. */
#include <stdio.h>
#include <stdint.h>
#include "lifecycle.h"

typedef uint16_t Row[4];
extern void pair_control(Row *);
extern void pair_probe(Row *);
static Row rows[6] __attribute__((aligned(16))) = {
    {100, 200, 300, 400}, {10, 20, 30, 40}
};

static unsigned check(unsigned first) {
    unsigned diff = 0;
    for (unsigned i = 0; i < 4; ++i) {
        diff += rows[first][i] != (uint16_t)(rows[0][i] + rows[1][i]);
        diff += rows[first+1][i] != (uint16_t)(rows[0][i] - rows[1][i]);
    }
    return diff;
}

int main(void) {
    TEST_START("BFLY11350");
    pair_control(rows);
    if (check(2)) {
        uart_puts("CONTROL;FAIL\n");
        uart_flush();
        return 10;
    }
    uart_puts("CONTROL;PASS\nBEFORE;FE098A1D\n");
    uart_flush();
    pair_probe(rows);
    uart_puts("AFTER;FE098A1D\n");
    unsigned diff = check(4);
    for (unsigned i = 0; i < 4; ++i) {
        diff += rows[2][i] != rows[4][i];
        diff += rows[3][i] != rows[5][i];
        printf("LANE;%u;%u;%u;%u;%u\n", i, (unsigned)rows[2][i],
               (unsigned)rows[3][i], (unsigned)rows[4][i], (unsigned)rows[5][i]);
    }
    printf("diff=%u\n", diff);
    uart_puts(diff ? "BFLYW;FAIL\n" : "BFLYW;PASS\n");
    TEST_DONE("BFLY11350");
    return diff ? 10 : 0;
}
