/* Per-kernel oracle. Compare the complete fixture, including guard bytes. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stddef.h>
#include "lifecycle.h"

typedef struct {
    uint32_t d[5];
    uint8_t *p[3];
    uint8_t x[64], y[64], z[64];
} Fixture;
typedef char valid_layout[(offsetof(Fixture,x)==32 && sizeof(Fixture)==224)?1:-1];
static Fixture actual __attribute__((aligned(16))), expected;
extern void exercise(Fixture *);
static uint32_t seed = 0x68080007;
static uint32_t sample(void) {
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    return seed;
}

static void oracle(Fixture *f) {
    uint32_t *d = f->d;
    unsigned dx=0,dy=0,dz=0;
    switch (CASE) {
    case 1: case 14: case 17:
        dx=dy=CASE==17?16:8;
        memcpy(f->y,f->x,dx);
        break;
    case 2: case 3: case 4:
        dx=dy=dz=8;
        for (unsigned i=0;i<8;i+=CASE==4?2:1) {
            unsigned sum=f->x[i]+f->y[i];
            if (CASE==4) {
                unsigned lo=f->x[i+1]+f->y[i+1];
                f->z[i+1]=lo;
                sum+=lo>>8;
            }
            f->z[i]=(CASE==3 && sum>255)?255:sum;
        }
        break;
    case 5: case 6: case 11:
        d[3]=d[2]+d[4];
        if (CASE==6) d[1]=d[0];
        break;
    case 7: d[3]=(d[3]&0xffff0000UL)|((d[2]+d[4])&65535UL); break;
    case 8: d[1]=18; d[2]+=18; break;
    case 9: case 10:
        d[1]+=d[0]; d[3]+=d[2];
        if (CASE==10) d[4]=0;
        break;
    case 12: d[3]=0U-d[2]; break;
    case 13: d[0]=18|d[1]; break;
    case 15: memcpy(d,f->x,16); dx=16; break;
    case 16: memset(f->y,0,32); dy=32; break;
    case 18: dx=dy=16; break;
    case 19: d[0]=1; break;
    case 20: dx=16; break;
    }
    f->p[0]=actual.x+dx;
    f->p[1]=actual.y+dy;
    f->p[2]=actual.z+dz;
}
int main(void) {
    unsigned long diff=0;
    TEST_START("EXT7");
    for (unsigned i=0;i<1024;++i) {
        memset(&actual,0,sizeof actual);
        for (unsigned j=0;j<5;++j) actual.d[j]=sample();
        for (unsigned j=0;j<64;++j) {
            actual.x[j]=sample()>>24;
            actual.y[j]=sample()>>24;
            actual.z[j]=sample()>>24;
        }
        expected=actual;
        oracle(&expected);
        exercise(&actual);
        diff+=memcmp(&actual,&expected,sizeof actual)!=0;
    }
    printf("case=%d cases=1024 diff=%lu %s\n",CASE,diff,diff?"FAIL":"PASS");
    TEST_DONE("EXT7");
    return diff?10:0;
}
