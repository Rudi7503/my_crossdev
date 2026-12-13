#include <stdio.h>
#include <string.h>
typedef unsigned char U;
extern void alias(U*,U*,int,int);
static U src[320],dst[320];
static char results[128][129];
int main(void){
 U *a=(U*)(((unsigned long)src+127)&~63UL),*p=(U*)(((unsigned long)dst+127)&~63UL);
 int errors=0,unstable=0;
 for(int n=0;n<4;n++){
  for(int j=0;j<128;j++)a[j]=(j*7+n*23+3)%193;
  for(int i=0;i<128;i++)for(int j=0;j<128;j++){
   memset(p-16,0xcd,80);
   alias(a,p,i,j);
   char code='?';
   int w=i>=32&&i<96?16:8;
   if(!memcmp(p,a,w))code='.';
   else if(!memcmp(p,a+64,w))code='X';
   else if(w==16&&!memcmp(p,a+64,8)&&!memcmp(p+8,a+8,8))code='L';
   else if(w==16&&!memcmp(p,a,8)&&!memcmp(p+8,a+64,8))code='H';
   else if(w==16&&!memcmp(p,a+64,8))code='B';
   else if(!memcmp(p,a+72,8))code='h';
   for(int k=-16;k<48;k++)if((k<0||k>=w)&&p[k]!=0xcd){errors++;break;}
   if(n && results[i][j]!=code){unstable++;code='!';}
   results[i][j]=code;
  }
 }
 for(int i=0;i<128;i++)printf("%03d %s\n",i,results[i]);
 printf("guards=%d unstable=%d\n",errors,unstable);
 return errors?5:0;
}
