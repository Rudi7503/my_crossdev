/* Independent single-copy oracles for the source-locked batch.
   Native m68k big-endian layout, checked before assembly is linked. */
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <stdio.h>
#include "lifecycle.h"

typedef struct {
    uint32_t d[5];
    uint8_t *p[3];
    uint8_t x[128], y[128], z[128], table[1024];
} Frame;
typedef char layout[(offsetof(Frame,x)==32 && offsetof(Frame,table)==416 && sizeof(Frame)==1440)?1:-1];
static Frame input __attribute__((aligned(16))), goal;
#include "kernels.h"
static uint32_t state=0x68080007;
static uint32_t random32(void) {
    state ^= state << 13;
    state ^= state >> 17;
    state ^= state << 5;
    return state;
}
static uint16_t word(const uint8_t *p) {return ((uint16_t)p[0]<<8)|p[1];}
static uint32_t get(const uint8_t *p) {return ((uint32_t)word(p)<<16)|word(p+2);}
static void put(uint8_t *p,uint32_t x) {
    p[0]=x>>24; p[1]=x>>16; p[2]=x>>8; p[3]=x;
}
static uint32_t low(uint32_t orig,uint32_t w) {return (orig&0xffff0000UL)|(w&65535UL);}
static void reference(int k) {
    Frame *f=&goal;
    uint32_t *d=f->d;
    uint8_t *x=f->x,*y=f->y,*z=f->z;
    int a=0,b=0,c=0;
    switch(k) {
    case ANTI_004: case BND_004: case TIM_004:
        for(int i=0;i<(k==TIM_004?5:4);++i) put(x+4*i,d[i]);
        if(k==ANTI_004) d[1]=(d[0]&65535UL)*(d[1]&65535UL);
        if(k==BND_004) d[4]++;
        break;
    case ANTI_005: put(x+1,d[2]);put(x+5,d[3]);break;
    case ANTI_007: d[0]+=16;break;
    case BND_002: case REG_003: case REG_005: d[3]=d[2]+d[4];break;
    case FUS_005: case PAT_002: memset(x,0,8);a=8;break;
    case MEM_001: put(x,d[2]);put(x+4,d[3]);break;
    case MEM_004: for(int i=0;i<4;i++)d[i]=get(x+16+4*i);a=32;break;
    case MEM_005: case PAT_005: a=b=k==MEM_005?8:32;memcpy(y,x,a);break;
    case MEM_901: case MEM_902: memset(x,0,32);memset(y,0,32);a=b=32;break;
    case MEM_903: case MEM_904:
        if(k==MEM_903) {memcpy(z,x,16);c=16;}
        for(int i=0;i<4;i++) {
            d[0]=(int32_t)get(x+4*i)>>4;
            y[2*i]=d[0]>>8;y[2*i+1]=d[0];
        }
        a=16;b=8;break;
    case MEM_905: d[1]=0;memset(y,0,32);b=32;break;
    case REG_001: d[2]=d[0];break;
    case REG_004: case TIM_002: break;
    case DCT_004: case DCT_007: {
        int n=k==DCT_004?4:8;
        for(int i=0;i<n;i++)for(int j=0;j<n;j++)
            memcpy(y+2*(i*n+j),x+2*(j*n+i),2);
        break;
    }
    case HUR_037:
        d[1]=d[0]+(int16_t)word(x)-d[2]+(int16_t)word(x+4)-d[4];
        d[3]=(uint32_t)(int16_t)word(x+4)-d[4];put(y,d[1]);a=8;b=4;break;
    case HUR_038: for(int i=0;i<10;i++)put(y+4*i,d[3]);b=40;break;
    case HUR_039: for(int i=0;i<5;i++)memcpy(y+8*i,x,8);b=40;break;
    case HUR_040: case HUR_063:
        d[0]=(int32_t)get(x)/(k==HUR_040?3L:0x168000L);
        if(k==HUR_063)d[0]&=15;
        put(y,d[0]);a=b=4;break;
    case MEM_940:
        d[0]=0xfffffffeUL;d[1]=0x08000000UL;d[2]=6;d[3]=1;d[4]+=6;
        put(y,d[0]);put(y+4,1);b=8;break;
    case MEM_976:
        d[4]=0xb671;d[3]=7;
        for(int i=0;i<3;i++)d[i]=((d[4]>>(13-3*i))&7)-3;
        break;
    case FFT_005: {
        unsigned i=word(y),j=word(y+2);
        d[0]=low(d[0],i);d[1]=low(d[1],j);
        d[2]=get(x+4*i);d[3]=get(x+4*j);
        put(x+4*i,d[3]);put(x+4*j,d[2]);b=4;break;
    }
    case HUR_006: {
        int n=(int8_t)x[0]+(int8_t)y[0];
        d[1]=n>127?127:n< -128?0xffffff80UL:low(d[1],n);
        d[2]=low(d[2],(int8_t)y[0]);x[0]=d[1];a=b=1;break;
    }
    case MEM_907: case MEM_908:
        d[1]=get(x);d[2]=k==MEM_907?26:23;
        d[0]=2*(d[1]>>d[2]);d[3]=low(d[3],word(f->table+d[0]));a=4;break;
    case AMX_009:
        for(int i=0;i<8;i+=2){
            int16_t l=word(x+i),r=word(y+i);
            d[1]=low(d[1],l>=r?l:r);d[2]=low(d[2],l>=r?0:r);
            d[3]=low(d[3],l>=r?0:65535);
            z[i]=d[1]>>8;z[i+1]=d[1];
        }
        a=b=c=8;break;
    }
    f->p[0]=input.x+a;
    f->p[1]=(k==REG_004||k==TIM_002)?input.x+8:input.y+b;
    f->p[2]=input.z+c;
}
int main(void) {
    unsigned failures=0;
    TEST_START("MIG7");
    for(int k=0;k<COUNT;k++) {
        unsigned diff=0;
        for(unsigned n=0;n<1024;n++) {
            for(int i=0;i<5;i++)input.d[i]=random32();
            for(unsigned i=32;i<sizeof input;i+=4)put((uint8_t*)&input+i,random32());
            if(k==FFT_005)put(input.y,get(input.y)&0x001f001fUL);
            goal=input;
            reference(k);
            kernels[k](&input);
            diff+=memcmp(&goal,&input,sizeof input)!=0;
        }
        printf("%s %u %s\n",names[k],diff,diff?"FAIL":"PASS");
        failures+=diff!=0;
    }
    TEST_DONE("MIG7");
    return failures?10:0;
}
