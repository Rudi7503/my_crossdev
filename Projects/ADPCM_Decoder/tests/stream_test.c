/* Cross-link with all production decoder objects. No file or audio side effects. */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
typedef struct { uint32_t pos, size; } Input;
static uint8_t data[15361];
static size_t read_ram(void *dst, size_t width, size_t count, FILE *file) {
    Input *in = (Input *)file;
    if (width != 1) abort();
    if (count > in->size - in->pos) count = in->size - in->pos;
    memcpy(dst, data + in->pos, count);
    in->pos += count;
    return count;
}
#define fread read_ram
#define ADPCM_TEST
#include "../ADPCM_Decoder.c"
#undef fread

static FileBitStream fast, ref;
static int16_t pcm[30722], golden[30722];

static int check(int l, int r, int ms) {
    int ch = r ? 2 : 1;
    Input x = {0,sizeof(data)}, y = x;
    ADPCM_Channel a = {-32768,88}, b = {32767,0}, c = a, d = b;
    memset(&fast,0,sizeof fast);
    memset(&ref,0,sizeof ref);
    fast.f = (FILE *)&x;
    ref.f = (FILE *)&y;
    const unsigned chunks[] = {0,1,7,13,31,15359,57,4093};
    unsigned calls = 0;
    for (unsigned i=0; !ref.eof && i<32; ++i) {
        unsigned n = chunks[i<8 ? i : 7];
        unsigned words = n*ch;
        memset(pcm,0x55,(words+2)*sizeof(*pcm));
        memset(golden,0xaa,words*sizeof(*golden));
        calls += !!decode_chunk(&fast,pcm,n,ch,l,r,ms,&a,&b,1);
        decode_chunk(&ref,golden,n,ch,l,r,ms,&c,&d,0);
        if (memcmp(pcm,golden,words*sizeof(*pcm)) || pcm[words]!=0x5555 ||
            pcm[words+1]!=0x5555 || a.pcm!=c.pcm || b.pcm!=d.pcm ||
            a.index!=c.index || b.index!=d.index || fast.eof!=ref.eof ||
            fast.bit_pos!=ref.bit_pos ||
            x.pos-fast.valid_bytes+fast.pos != y.pos-ref.valid_bytes+ref.pos) {
            unsigned k=0;
            while(k<words && pcm[k]==golden[k]) ++k;
            printf("FAIL %d/%d ms=%d chunk=%u word=%u\n",l,r,ms,i,k);
            return 1;
        }
    }
    return !calls || !ref.eof;
}

#ifdef STREAM_BENCH
/* Application-level companion to MEM-978/979. RAM input, fixed 4-bit stereo.
 * The legacy loop uses the same corrected kernel for a fair comparison. */
extern void snapshot(uint32_t *p);
static void batch(int variant) {
    Input src = {0,7680};
    ADPCM_Channel a = {0,0}, b = {0,0};
    fast.f = (FILE *)&src;
    fast.pos = fast.valid_bytes = fast.bit_pos = fast.eof = 0;
    if (variant == 0) {
        for (unsigned i=0;i<512;i++) {
            uint8_t block[15];
            for (int j=0;j<15;j++) block[j] = read_bits_file(&fast,8);
            decode_4bit_stereo_asm(block,pcm+30*i,&a,&b,1);
        }
    } else {
        decode_chunk(&fast,pcm,7680,2,4,4,0,&a,&b,1);
        if (variant == 2) {
            PostFilterState state[2] = {0};
            apply_postfilter(pcm,7680,2,0,state);
        }
    }
}

static int compare(const void *x, const void *y) {
    uint32_t a=*(const uint32_t *)x, b=*(const uint32_t *)y;
    return (a>b)-(a<b);
}

static int bench(int variant) {
    uint32_t times[100], before[8], after[8], sum[8]={0};
    batch(variant);
    if (!variant) memcpy(golden,pcm,30720);
    if (variant==1 && memcmp(golden,pcm,30720)) return 1;
    for (int pass=0;pass<3;pass++) {
        for (int i=0;i<100;i++) {
            Forbid();
            if (pass<2) {
                uint32_t start=get_ccc();
                batch(variant);
                times[i]=get_ccc()-start;
            } else {
                snapshot(before);
                batch(variant);
                snapshot(after);
                for (int k=0;k<8;k++) sum[k]+=after[k]-before[k];
            }
            Permit();
        }
    }
    qsort(times,100,sizeof(*times),compare);
    printf("BENCH;%u;%d;%lu;%lu",STREAM_BUF_SIZE,variant,
           (unsigned long)times[0],(unsigned long)times[50]);
    for(int k=0;k<8;k++) printf(";%lu",(unsigned long)sum[k]);
    printf("\n");
    return 0;
}
#endif

/* Original decimal weights, independent history via the raw input. */
static int check_filters(void) {
    static const double coeff[10][4] = {
        {.125,.625},{.125,.75},{.125,.875},{.25,.5},{.25,.625},
        {.0625,.125,.1875,.25},{.125,.125,.125,.25},{.1875,.125,.0625,.25},
        {.25,.125,0,.25},{.3125,.625,0,.25}
    };
    for (int ch=1;ch<=2;ch++) {
        for (int f=-1;f<10;f++) {
            PostFilterState s[2]={0};
            int16_t *raw = golden+12;
            memset(golden,0,24);
            memcpy(raw,data,4096*ch);
            for (int i=0;i<32;i++) raw[i]=i<16 ? -32768 : 32767;
            memcpy(pcm,raw,4096*ch);
            apply_postfilter(pcm,3,ch,f,s);
            apply_postfilter(pcm+3*ch,2045,ch,f,s);
            for (int i=0;i<2048*ch;i++) {
                double y=raw[i];
                if (f>=0) {
                    const double *t=coeff[f];
                    const int16_t *x=raw+i;
                    if (f<5) y=(x[0]+x[-2*ch])*t[0]+x[-ch]*t[1];
                    else y=(x[0]+x[-6*ch])*t[0]+(x[-ch]+x[-5*ch])*t[1]
                         +(x[-2*ch]+x[-4*ch])*t[2]+x[-3*ch]*t[3];
                }
                if (pcm[i]!=clamp((int32_t)y,-32768,32767)) {
                    printf("FAIL filter=%d channels=%d word=%d\n",f,ch,i);
                    return 1;
                }
            }
        }
    }
    puts("FIR;mono+stereo;bypass+0..9;PASS");
    return 0;
}

int main(void) {
    adpcm_enable_e_context();
    uint32_t v = 1234567;
    for (unsigned i=0;i<sizeof(data);i++) {
        v ^= v<<13; v ^= v>>17; v ^= v<<5;
        data[i] = v;
    }
    int errors = check_filters();
    for (int l=2;l<=6;l++)
        errors += check(l,0,0) + check(l,l,0) + check(l,l,1);
    errors += check(3,2,1) + check(4,2,1) + check(5,3,1);
#ifdef STREAM_BENCH
    for (int i=0;!errors && i<3;i++) errors+=bench(i);
#endif
    printf("STREAM;%d;18 modes;errors=%d;%s\n",STREAM_BUF_SIZE,errors,errors?"FAIL":"PASS");
    return errors;
}
