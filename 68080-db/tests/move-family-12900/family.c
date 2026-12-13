#include <stdio.h>
#include <string.h>
typedef unsigned char U;
extern unsigned probe(U*,U*,int);
static U src[320],dst[320];
int main(void){
 U *a0=(U*)(((unsigned long)src+127)&~63UL),*p0=(U*)(((unsigned long)dst+127)&~63UL);
 for(int k=START;k<START+3;k++){
  int w=8<<(k%3),passed=0,guards=0,counts[5]={0},step=0;
  unsigned first=0;
  for(int n=0;n<1024;n++){
   U *a=a0+(n&31),*p=p0+(n>>5);
   for(int j=0;j<96;j++)a[j]=(j*7+n*13+3)%193;
   memset(dst,0xcd,sizeof dst);
   unsigned d=probe(a,p,k);
   if(!n)first=d;
   if(d==((unsigned)w<<16|w))step++;
   int len=0;while(len<64&&p[len]==a[len])len++;
   counts[len==0?0:len==8?1:len==16?2:len==32?3:4]++;
   int err=0;
   for(int i=-32;i<96;i++)if((i<0||i>=w)&&p[i]!=0xcd)err++;
   guards+=!!err;
   passed+=len==w&&!err;
  }
  printf("%d width=%d pass=%d guard=%d step=%d inc=%lu/%lu len0/8/16/32/other=%d/%d/%d/%d/%d\n",k,w,passed,guards,step,first>>16,first&65535,counts[0],counts[1],counts[2],counts[3],counts[4]);fflush(stdout);
 }
 return 0;
}
