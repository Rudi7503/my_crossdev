#include <string.h>
#include <stdio.h>
typedef unsigned char U;
extern void alias(U*,U*,int,int);
static U src[320],dst[320];
int main(void){
 U *a=(U*)(((unsigned long)src+127)&~63UL),*p=(U*)(((unsigned long)dst+127)&~63UL);
 int cases[][2]={{0,32},{32,0},{32,64},{64,32},{32,96},{96,32},{40,104},{104,40},{0,1},{32,33}};
 for(int j=0;j<160;j++)a[j]=j;
 for(int k=0;k<10;k++)for(int t=0;t<4;t++){
  int offset=(int[]){0,1,8,15}[t];memset(dst,0xcd,sizeof dst);
  alias(a+offset,p,cases[k][0],cases[k][1]);
  printf("%d %d +%d ",cases[k][0],cases[k][1],offset);
  for(int j=0;j<24;j++)printf("%02x",p[j]);puts("");
 }
 return 0;
}
