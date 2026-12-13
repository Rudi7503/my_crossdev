#include <stdio.h>
#include <string.h>
typedef unsigned char U;
extern void bulk(U*,U*,int);
static U src[9000],dst[9000];
int main(void){
 U *a0=(U*)(((unsigned long)src+127)&~63UL),*p0=(U*)(((unsigned long)dst+127)&~63UL);
 int errors=0;
 for(int k=0;k<9;k++){
  int w=k%3?16:8,bytes=k<6?4096:w*32,passed=0,guards=0;
  unsigned seed=1234567;
  for(int n=0;n<1024;n++){
   U *a=a0+(n&31),*p=p0+(n>>5);
   for(int j=0;j<(k>=3&&k<6?w:bytes);j++){seed=seed*1664525u+1013904223u;a[j]=seed>>24;}
   memset(dst,0xcd,sizeof dst);
   bulk(a,p,k);
   int ok=1;
   if(k>=3&&k<6){
    for(int j=0;j<bytes;j+=w)if(memcmp(p+j,a,w)){ok=0;break;}
   }else ok=!memcmp(p,a,bytes);
   for(int j=-32;j<0;j++)if(p[j]!=0xcd||p[bytes+j+32]!=0xcd){guards++;ok=0;break;}
   passed+=ok;
  }
  printf("mode=%d bytes=%d pass=%d guards=%d\n",k,bytes,passed,guards);
  errors+=1024-passed;
 }
 return errors?5:0;
}
