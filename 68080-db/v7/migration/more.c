/* Big-endian 68080: independent scalar semantics for straight-line kernels. */
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <stdio.h>
#include "lifecycle.h"
typedef union { uint64_t q; uint16_t w[4]; uint8_t b[8]; uint32_t l[2]; } V;
typedef struct { uint32_t d[5]; uint8_t *a[5]; V e[24]; uint8_t mem[5][256]; } Frame;
typedef char layout[(offsetof(Frame,e)==40 && offsetof(Frame,mem)==232 && sizeof(Frame)==1512)?1:-1];
static Frame input __attribute__((aligned(16))), goal;
static uint32_t state=0x68080007;
static uint32_t rnd(void){
    state^=state<<13;state^=state>>17;state^=state<<5;return state;
}
static V fetch(uint8_t *p){V v;memcpy(&v,p,8);return v;}
static void save(uint8_t *p,V v){memcpy(p,&v,8);}
static V perm(uint32_t m,V x,V y){
    V z;
    for(int i=7;i>=0;i--,m>>=4)z.b[i]=(m&8)?y.b[m&7]:x.b[m&7];
    return z;
}
static uint8_t sat(int x){return x<0?0:x>255?255:x;}
static uint32_t get4(uint8_t *p){uint32_t x;memcpy(&x,p,4);return x;}
static uint16_t get2(uint8_t *p){uint16_t x;memcpy(&x,p,2);return x;}
static void put4(uint8_t *p,uint32_t x){memcpy(p,&x,4);}
static void put2(uint8_t *p,uint16_t x){memcpy(p,&x,2);}
#include "vector.h"
int main(void){
    int failed=0;
    TEST_START("VEC7");
    for(unsigned k=0;k<sizeof tests/sizeof tests[0];k++){
        unsigned diff=0;
        for(int test=0;test<1024;test++){
            for(unsigned i=0;i<sizeof input;i+=4){
                uint32_t v=rnd();
                memcpy((uint8_t*)&input+i,&v,4);
            }
            for(int j=0;j<5;j++){
                input.a[j]=input.mem[j];
                input.d[j]&=31;
            }
            if(!strcmp(tests[k].name,"BLT-006") && test<32){
                for(int j=0;j<8;j++){
                    input.mem[0][j]=255;
                    input.mem[1][j]=0;
                    input.mem[2][j]=8*test+j;
                }
            }
            goal=input;
            tests[k].model(&goal);
            tests[k].kernel(&input);
            if(test==0 && memcmp(&goal,&input,sizeof input)){
                for(unsigned j=0;j<sizeof input;j++)if(((uint8_t*)&goal)[j]!=((uint8_t*)&input)[j]){
                    printf("offset%u expected%02x actual%02x ",j,((uint8_t*)&goal)[j],((uint8_t*)&input)[j]);break;
                }
            }
            diff+=memcmp(&goal,&input,sizeof input)!=0;
        }
        printf("%s %u %s\n",tests[k].name,diff,diff?"FAIL":"PASS");
        failed+=diff!=0;
    }
    TEST_DONE("VEC7");
    return failed?10:0;
}
