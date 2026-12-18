#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct {
    unsigned y, h, x, w;
} Span;

static unsigned read16(const unsigned char *p) {
    return ((unsigned)p[0] << 8) | p[1];
}

static uint32_t read32(const unsigned char *p) {
    return ((uint32_t)read16(p) << 16) | read16(p + 2);
}

static uint32_t hash_word(uint32_t hash, unsigned word) {
    hash = (hash ^ (word >> 8)) * UINT32_C(16777619);
    return (hash ^ (word & 255)) * UINT32_C(16777619);
}

static uint32_t span_hash(const unsigned char *p, unsigned w, unsigned h, unsigned pitch) {
    if (w*h < 256)
        return UINT32_MAX;
    Span *spans = calloc(h, sizeof(*spans));
    if (!spans)
        exit(2);
    unsigned count = 0, area = 0;
    unsigned first = 0, last = 0, left = 0, right = 0;
    int open = 0;
    for (unsigned y = 0; y <= h; ++y) {
        const unsigned char *row = p + y*pitch;
        unsigned l = 0, r = w;
        if (y < h) {
            while (l < w && !read16(row + 2*l))
                ++l;
            while (r > l && !read16(row + 2*(r-1)))
                --r;
        } else {
            l = w;
        }
        if (open) {
            unsigned next_l = l < left ? l : left;
            unsigned next_r = r > right ? r : right;
            int extra = (int)((next_r-next_l)*(y-first+1))
                      - (int)((right-left)*(y-first)) - (int)(r-l);
            if (y < h && l == w && right-left < 64)
                continue;
            if (l < w && extra < 64) {
                last = y;
                left = next_l;
                right = next_r;
                continue;
            }
            spans[count++] = (Span){first,last-first+1,left,right-left};
            area += (last-first+1)*(right-left);
            open = 0;
        }
        if (l < w) {
            open = 1;
            first = last = y;
            left = l;
            right = r;
        }
    }
    uint32_t hash = UINT32_MAX;
    if (!count || area+(count-1)*64 < w*h) {
        hash = hash_word(UINT32_C(2166136261),count);
        for (unsigned i = 0; i < count; ++i) {
            hash = hash_word(hash,spans[i].y);
            hash = hash_word(hash,spans[i].h);
            hash = hash_word(hash,spans[i].x);
            hash = hash_word(hash,spans[i].w);
        }
    }
    free(spans);
    return hash;
}

int main(int argc, char **argv) {
    if (argc != 2)
        return 2;
    FILE *f = fopen(argv[1],"rb");
    if (!f)
        return 2;
    fseek(f,0,SEEK_END);
    size_t size = (size_t)ftell(f);
    rewind(f);
    unsigned char *bank = malloc(size);
    if (!bank || fread(bank,1,size,f) != size)
        return 2;
    fclose(f);
    if (size < 8+2573*16 || read32(bank+4) < 2573)
        return 2;
    for (unsigned index = 2560; index <= 2572; ++index) {
        const unsigned char *entry = bank + 8 + index*16;
        unsigned w = read32(entry), h = read32(entry+4);
        unsigned pitch = read32(entry+8), offset = read32(entry+12);
        if (offset > size || (size_t)pitch*h > size-offset)
            return 2;
        printf("%u,%u,%08x\n",index,w,(unsigned)span_hash(bank+offset,w,h,pitch));
    }
    free(bank);
    return 0;
}
