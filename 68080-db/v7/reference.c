/* Independent scalar oracle for the generated kernel, outside timing. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "lifecycle.h"

typedef struct {
    int16_t block[64];
    uint8_t prediction[64];
    uint16_t output[32];
    uint8_t zero[8];
} Fixture;
static Fixture f __attribute__((aligned(16)));
extern void verify_kernel(Fixture *);
static uint32_t state = 0x68080007;
static uint16_t sample(void) {
    state = state * 1664525UL + 1013904223UL;
    return state >> 16;
}

int main(void) {
    unsigned long diff = 0;
    TEST_START("V7REF");
    for (unsigned n=0; n<1024; ++n) {
        uint16_t expected[32] = {0};
        for (unsigned i=0; i<64; ++i) {
            f.block[i] = KIND == 3 ? (int)(sample() % 513) - 256 : (int16_t)sample();
            f.prediction[i] = sample() & 255;
        }
        for (unsigned i=0; i<4; ++i) {
            uint32_t left = (f.prediction[2*i] << 8) | f.prediction[2*i+1];
            uint32_t right = (uint16_t)f.block[i];
            if (KIND <= 2) {
                expected[i] = left + right;
                expected[4+i] = left - right;
            } else if (KIND >= 4) {
                for (unsigned j=0; j<4; ++j) {
                    unsigned count = KIND == 4 ? (j == 0 ? 4 : 0) : 1;
                    expected[j*4+i] = right + left * count * REPS;
                }
            }
        }
        if (KIND == 3) {
            for (unsigned i=0; i<64; ++i) {
                int x = 2 * f.block[(i%8)*8+i/8] + f.prediction[i];
                ((uint8_t *)expected)[i] = x < 0 ? 0 : x > 255 ? 255 : x;
            }
        }
        unsigned words = KIND == 3 ? 32 : KIND <= 2 ? 8 : 16;
        for (unsigned i=0; i<words; ++i) f.output[i] = ~expected[i];
        verify_kernel(&f);
        for (unsigned i=0; i<words; ++i) diff += expected[i] != f.output[i];
    }
    printf("kind=%d reps=%d cases=1024 diff=%lu %s\n",KIND,REPS,diff,diff?"FAIL":"PASS");
    TEST_DONE("V7REF");
    return diff ? 10 : 0;
}
