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
static uint32_t rot(uint32_t x) { return x>>16 | x<<16; }
static void half(uint8_t *p,uint32_t x) { p[0]=x>>8; p[1]=x; }
static void reference(int k) {
    uint32_t *d=goal.d;
    uint8_t *x=goal.x,*y=goal.y,*z=goal.z,*t=goal.table;
    uint32_t u,v,w;
    int a=0,b=0,c=0;
    switch(k) {
    case DCT_002:
        d[0]=16384;
        for(int i=0;i<16;i+=2) {
            d[1]=low(d[1],word(x+i));
            d[2]=(int16_t)d[1]*(int16_t)word(y+i);
            d[0]+=d[2];
        }
        d[0]=(int32_t)d[0]>>15;
        half(z,d[0]);break;
    case FFT_002: {
        int32_t r=(int16_t)word(z),i=(int16_t)word(z+2);
        int32_t p=(int16_t)word(y),q=(int16_t)word(y+2);
        int32_t l=(int16_t)word(x),h=(int16_t)word(x+2);
        int32_t re=(int32_t)((uint32_t)(r*p)-i*q)>>15;
        int32_t im=(int32_t)((uint32_t)(r*q)+i*p)>>15;
        d[0]=(h-im)>>1;d[1]=im;d[2]=(l+re)>>1;d[3]=(h+im)>>1;d[4]=(l-re)>>1;
        half(t,d[2]);half(t+2,d[3]);half(t+512,d[4]);half(t+514,d[0]);break;
    }
    case HUR_002:
        u=word(x);d[2]=low(d[2],u);
        d[0]=rot(((u&31)*100+1)*257);
        v=rot((((u>>5)&63)*150+1)*257);
        w=rot(((u>>11)*200+1)*257);
        d[4]=low(v,v<<5);d[3]=low(w,(w<<11)|d[4]|d[0]);
        half(y,d[3]);a=b=2;break;
    case HUR_004:
        u=word(x)*65537u&0x07e0f81fu;v=word(z)*65537u&0x07e0f81fu;
        d[2]=(uintptr_t)input.y;
        w=((u*(uintptr_t)(input.table+512)+v*d[2])>>5)&0x07e0f81fu;
        w=(w*d[3]>>3)&0x07e0f81fu;
        d[1]=rot(w);d[0]=low(w,w|d[1]);half(t,d[0]);a=c=2;break;
    case HUR_016:
        d[0]=20;
        for(int i=1;i<=3;i++)d[i]=(get(x+4*i-4)*52429u)>>20;
        d[4]=get(x)-19*d[1]+d[2]+d[3];put(y,d[4]);a=12;b=4;break;
    case HUR_021:
        u=get(x)*get(x+4)*43691u;d[0]=((int32_t)u>>20)+(u>>31);
        d[1]=0;d[2]=20;put(y,d[0]);a=8;b=4;break;
    case HUR_023:
        d[1]++;c=d[4];put(t,(uintptr_t)input.z+d[4]);break;
    case HUR_030: case HUR_065:
        for(int i=0;i<4;i++){
            int j=2*(i%2);u=get(y+4*i);
            d[j+1]=k==HUR_030?(u>>2)&0x39e739e7u:(u>>3)&0x18e318e3u;
            d[j]=get(x+4*i)+(k==HUR_030?u-d[j+1]:((u>>1)&0x7bef7befu)+d[j+1]);
            put(y+4*i,d[j]);
        }
        a=b=16;break;
    case HUR_035:
        u=(int32_t)d[4]>>16;v=(int32_t)(uintptr_t)input.x>>16;
        put(y,u);put(y+4,v);d[0]=u+16;d[1]=v+16;d[4]+=d[2];a=d[3];b=8;break;
    case HUR_036:
        d[0]=(int16_t)word(z);d[3]=(uint32_t)(int16_t)word(x+4)-d[4];
        d[1]=(int16_t)word(x)-d[2]+d[0]+d[3];put(y,d[1]);a=8;b=4;break;
    case HUR_041: case HUR_064: {
        u=get(x);
        int64_t product=(int64_t)(int32_t)u*(k==HUR_041?0x55555556:0x5b05b05c);
        if(k==HUR_041){d[0]=0;d[1]=(product>>32)+(product<0);}
        else {d[0]=product;d[1]=((product>>51)+(u>>31))&15;d[2]=u*2;d[3]=0;}
        put(y,d[1]);a=b=4;break;
    }
    case MEM_916: case MEM_917:
        d[2]=715827882;
        for(int i=0;i<3;i++){
            int32_t n=(x[i]&3)-1;
            d[0]=(n*715827882)>>13;
            if(k==MEM_916){d[1]=n<0?0xfffc0000u:0;d[3]=18;}
            put(y+4*i,d[0]);
        }
        a=3;b=12;break;
    case MEM_939:
        d[2]=low(d[2],4);d[4]+=d[2]+2;d[1]=(0x08000000u<<(d[2]&31))*2;
        d[0]=0xfffffffeu;d[3]=1;put(y,d[0]);put(y+4,d[3]);b=8;break;
    case MEM_946: case MEM_947:
        d[4]=0;d[0]=k==MEM_946?4:16384;
        for(int i=0;i<6;i++){
            u=get(z+4*i);v=(int32_t)u>>4;half(t+2*i,v);
            if(k==MEM_946){d[2]=(int32_t)u>>31;d[3]=v;d[4]|=u^d[2];}
            else {d[3-i%2]=v+16384;d[4]|=v+16384;}
        }
        goal.p[0]=input.z+24;goal.p[1]=input.table+12;goal.p[2]=input.z;return;
    }
    goal.p[0]=input.x+a;goal.p[1]=input.y+b;goal.p[2]=input.z+c;
}
int main(void) {
    unsigned failures=0;
    TEST_START("SC18");
    for(int k=0;k<COUNT;k++) {
        unsigned diff=0;
        for(unsigned n=0;n<1024;n++) {
            for(int i=0;i<5;i++)input.d[i]=random32();
            for(unsigned i=32;i<sizeof input;i+=4)put((uint8_t*)&input+i,random32());
            if(k==HUR_023)input.d[4]&=127;
            if(k==HUR_035)input.d[3]&=127;
            goal=input;
            reference(k);
            kernels[k](&input);
            diff+=memcmp(&goal,&input,sizeof input)!=0;
        }
        printf("%s %u %s\n",names[k],diff,diff?"FAIL":"PASS");
        failures+=diff!=0;
    }
    TEST_DONE("SC18");
    return failures?10:0;
}
