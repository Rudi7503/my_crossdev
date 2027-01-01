#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

#include "config.h"
#include "global.h"
#include "fixed.h"
#include "stream.h"
#include "frame.h"
#include "synth.h"
#include "test_mp3.h"

extern uint32_t get_ccc(void);
extern void synth_slot_080(const mad_fixed_t (*fe)[8], const mad_fixed_t (*fx)[8],
                           const mad_fixed_t (*fo)[8], const mad_fixed_t (*D)[32],
                           unsigned int pe, unsigned int po, mad_fixed_t *pcm1);
extern void synth_slot_mac_080(const mad_fixed_t (*fe)[8], const mad_fixed_t (*fx)[8],
                               const mad_fixed_t (*fo)[8], const mad_fixed_t (*D)[32],
                               unsigned int pe, unsigned int po, mad_fixed_t *pcm1);
extern int32_t mad_synth_tap16_080(const int32_t *fx, const int32_t *fe,
                                   const int32_t *d_po, const int32_t *d_pe);
extern void III_overlap_080(const int32_t output[36], int32_t overlap[18],
                            int32_t sample[18][32], unsigned int sb);
extern void output_pcm_stereo_080(const int32_t *left, const int32_t *right,
                                  int16_t *out_l, int16_t *out_r, uint32_t count);
extern void output_pcm_monomix_080(const int32_t *left, const int32_t *right,
                                   int16_t *out_l, uint32_t count);

static int32_t mad_synth_tap16_c_ref(const int32_t *fx, const int32_t *fe,
                                     const int32_t *d_po, const int32_t *d_pe)
{
    mad_fixed64hi_t hi;
    mad_fixed64lo_t lo;
    MAD_F_ML0(hi, lo, fx[0], d_po[0]);
    MAD_F_MLA(hi, lo, fx[1], d_po[14]);
    MAD_F_MLA(hi, lo, fx[2], d_po[12]);
    MAD_F_MLA(hi, lo, fx[3], d_po[10]);
    MAD_F_MLA(hi, lo, fx[4], d_po[8]);
    MAD_F_MLA(hi, lo, fx[5], d_po[6]);
    MAD_F_MLA(hi, lo, fx[6], d_po[4]);
    MAD_F_MLA(hi, lo, fx[7], d_po[2]);
    MAD_F_MLN(hi, lo);
    MAD_F_MLA(hi, lo, fe[0], d_pe[0]);
    MAD_F_MLA(hi, lo, fe[1], d_pe[14]);
    MAD_F_MLA(hi, lo, fe[2], d_pe[12]);
    MAD_F_MLA(hi, lo, fe[3], d_pe[10]);
    MAD_F_MLA(hi, lo, fe[4], d_pe[8]);
    MAD_F_MLA(hi, lo, fe[5], d_pe[6]);
    MAD_F_MLA(hi, lo, fe[6], d_pe[4]);
    MAD_F_MLA(hi, lo, fe[7], d_pe[2]);
    return MAD_F_MLZ(hi, lo);
}

static void III_overlap_c_ref(const int32_t output[36], int32_t overlap[18],
                              int32_t sample[18][32], unsigned int sb)
{
    for (unsigned int i = 0; i < 18; ++i) {
        sample[i][sb] = output[i + 0] + overlap[i];
        overlap[i]    = output[i + 18];
    }
}

static inline int16_t round_sample_16(mad_fixed_t sample)
{
    enum { bits = 16 };
    sample += (1L << (MAD_F_FRACBITS - bits));
    if (sample >= MAD_F_ONE)
        sample = MAD_F_ONE - 1;
    else if (sample < -MAD_F_ONE)
        sample = -MAD_F_ONE;
    return (int16_t)(sample >> (MAD_F_FRACBITS + 1 - bits));
}

static void output_pcm_stereo_c(const mad_fixed_t *left, const mad_fixed_t *right,
                                int16_t *out_l, int16_t *out_r, uint32_t count)
{
    while (count--) {
        *out_l++ = round_sample_16(*left++);
        *out_r++ = round_sample_16(*right++);
    }
}

static void output_pcm_monomix_c(const mad_fixed_t *left, const mad_fixed_t *right,
                                 int16_t *out_l, uint32_t count)
{
    while (count--) {
        mad_fixed_t mix = (*left++ >> 1) + (*right++ >> 1);
        *out_l++ = round_sample_16(mix);
    }
}

int main(void)
{
    static struct mad_stream stream;
    static struct mad_frame frame;
    static struct mad_synth synth;
    static int16_t pcm_l[1152], pcm_r[1152];
    uint32_t t0, t1, i;

    printf("====================================================================\n");
    printf(" MPEGA_Harness (Vampire V4 68080) - Hi-Fi Q4.28 C-Baseline\n");
    printf("====================================================================\n");

    /* 1. Measure real MP3 frame decode (Huffman + Requant + Stereo + IMDCT + OLA) */
    uint32_t total_frame_cyc = 0;
    uint32_t total_synth_cyc = 0;
    uint32_t frames_ok = 0;

    for (int pass = 0; pass < 4; pass++) {
        mad_stream_init(&stream);
        mad_frame_init(&frame);
        mad_synth_init(&synth);
        mad_stream_buffer(&stream, test_mp3, sizeof(test_mp3));

        while (1) {
            t0 = get_ccc();
            int rc = mad_frame_decode(&frame, &stream);
            t1 = get_ccc();
            if (rc != 0) {
                if (MAD_RECOVERABLE(stream.error))
                    continue;
                break;
            }

            uint32_t cf = t1 - t0;
            t0 = get_ccc();
            mad_synth_frame(&synth, &frame);
            t1 = get_ccc();
            uint32_t cs = t1 - t0;

            if (pass > 0) { /* skip pass 0 warmup */
                total_frame_cyc += cf;
                total_synth_cyc += cs;
                frames_ok++;
            }
        }

        mad_synth_finish(&synth);
        mad_frame_finish(&frame);
        mad_stream_finish(&stream);
    }

    uint32_t avg_frame = frames_ok ? (total_frame_cyc / frames_ok) : 0;
    uint32_t avg_synth = frames_ok ? (total_synth_cyc / frames_ok) : 0;

    /* 2. Measure OutputPCM (stereo round + mono-mix round, 1152 samples) */
    mad_synth_init(&synth);
    memset(&frame, 0, sizeof(frame));
    frame.header.layer = MAD_LAYER_III;
    frame.header.mode = MAD_MODE_STEREO;
    frame.header.samplerate = 44100;
    for (unsigned int ch = 0; ch < 2; ch++)
        for (unsigned int s = 0; s < 36; s++)
            for (unsigned int sb = 0; sb < 32; sb++)
                frame.sbsample[ch][s][sb] = (int32_t)(((s * 31 + sb * 17 + ch * 13) & 0x3FF) - 512) << 18;
    mad_synth_frame(&synth, &frame);

    output_pcm_stereo_c(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l, pcm_r, 1152);
    t0 = get_ccc();
    for (i = 0; i < 50; i++) {
        output_pcm_stereo_c(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l, pcm_r, 1152);
    }
    t1 = get_ccc();
    uint32_t cyc_pcm_stereo = (t1 - t0) / 50;

    output_pcm_monomix_c(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l, 1152);
    t0 = get_ccc();
    for (i = 0; i < 50; i++) {
        output_pcm_monomix_c(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l, 1152);
    }
    t1 = get_ccc();
    uint32_t cyc_pcm_mono = (t1 - t0) / 50;

    uint32_t avg_total = avg_frame + avg_synth + cyc_pcm_stereo;

    printf(" Real MP3 frames measured           : %lu\n", (unsigned long)frames_ok);
    printf(" mad_frame_decode (Layer3+IMDCT)    : %8lu cycles / frame (%2lu%%)\n",
           (unsigned long)avg_frame, avg_total ? (unsigned long)(avg_frame * 100 / avg_total) : 0UL);
    printf(" mad_synth_frame  (dct32+synth_full): %8lu cycles / frame (%2lu%%)\n",
           (unsigned long)avg_synth, avg_total ? (unsigned long)(avg_synth * 100 / avg_total) : 0UL);
    printf(" OutputPCM Stereo Round (1152 smp)  : %8lu cycles / frame (%2lu%%)\n",
           (unsigned long)cyc_pcm_stereo, avg_total ? (unsigned long)(cyc_pcm_stereo * 100 / avg_total) : 0UL);
    printf(" OutputPCM MonoMix Round (1152 smp) : %8lu cycles / frame\n",
           (unsigned long)cyc_pcm_mono);
    printf(" Total DSP / frame                  : %8lu cycles\n", (unsigned long)avg_total);
    printf("====================================================================\n");

    /* 3. Verify & Benchmark P2: III_overlap_080 vs C-Reference */
    {
        static int32_t out36[36], ov_c[18], ov_a[18];
        static int32_t smp_c[18][32], smp_a[18][32];
        for (i = 0; i < 36; i++) out36[i] = (int32_t)((i * 1234567) - 20000000);
        for (i = 0; i < 18; i++) ov_c[i] = ov_a[i] = (int32_t)((i * 654321) - 5000000);
        memset(smp_c, 0, sizeof(smp_c));
        memset(smp_a, 0, sizeof(smp_a));

        III_overlap_c_ref(out36, ov_c, smp_c, 5);
        III_overlap_080(out36, ov_a, smp_a, 5);

        int cmp_ov = memcmp(ov_c, ov_a, sizeof(ov_c));
        int cmp_sm = memcmp(smp_c, smp_a, sizeof(smp_c));

        t0 = get_ccc();
        for (i = 0; i < 200; i++) III_overlap_c_ref(out36, ov_c, smp_c, 5);
        t1 = get_ccc();
        uint32_t cyc_ov_c = (t1 - t0) / 200;

        t0 = get_ccc();
        for (i = 0; i < 200; i++) III_overlap_080(out36, ov_a, smp_a, 5);
        t1 = get_ccc();
        uint32_t cyc_ov_a = (t1 - t0) / 200;

        printf(" P2 III_overlap C-Ref               : %8lu cycles\n", (unsigned long)cyc_ov_c);
        printf(" P2 III_overlap_080 (68080 ASM)     : %8lu cycles (memcmp: %s)\n",
               (unsigned long)cyc_ov_a, (cmp_ov == 0 && cmp_sm == 0) ? "PASS (0)" : "FAIL");
        printf("====================================================================\n");
    }

    /* 4. Verify & Benchmark P1: mad_synth_tap16_080 vs C-Reference */
    {
        static int32_t fx[8], fe[8], d_po[16], d_pe[16];
        for (i = 0; i < 8; i++) {
            fx[i] = (int32_t)(((i * 97) - 350) << 19);
            fe[i] = (int32_t)(((i * 73) - 210) << 19);
        }
        for (i = 0; i < 16; i++) {
            d_po[i] = (int32_t)(((i * 53) - 400) << 18);
            d_pe[i] = (int32_t)(((i * 61) - 450) << 18);
        }
        int32_t ref_v = mad_synth_tap16_c_ref(fx, fe, d_po, d_pe);
        int32_t asm_v = mad_synth_tap16_080(fx, fe, d_po, d_pe);

        t0 = get_ccc();
        volatile int32_t sink = 0;
        for (i = 0; i < 200; i++) sink ^= mad_synth_tap16_c_ref(fx, fe, d_po, d_pe);
        t1 = get_ccc();
        uint32_t cyc_p1_c = (t1 - t0) / 200;

        t0 = get_ccc();
        for (i = 0; i < 200; i++) sink ^= mad_synth_tap16_080(fx, fe, d_po, d_pe);
        t1 = get_ccc();
        uint32_t cyc_p1_a = (t1 - t0) / 200;

        printf(" P1 synth_tap16 C-Ref               : %8lu cycles (val=%ld)\n", (unsigned long)cyc_p1_c, (long)ref_v);
        printf(" P1 synth_tap16_080 (68080 ASM)     : %8lu cycles (val=%ld, %s)\n",
               (unsigned long)cyc_p1_a, (long)asm_v, (ref_v == asm_v) ? "PASS (0)" : "FAIL");
        printf("====================================================================\n");
    }

    /* 5. Verify & Benchmark P3: output_pcm_stereo_080 & monomix_080 */
    {
        static int16_t pcm_l_asm[1152], pcm_r_asm[1152];
        output_pcm_stereo_c(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l, pcm_r, 1152);
        output_pcm_stereo_080(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l_asm, pcm_r_asm, 1152);
        int cmp_sl = memcmp(pcm_l, pcm_l_asm, sizeof(pcm_l));
        int cmp_sr = memcmp(pcm_r, pcm_r_asm, sizeof(pcm_r));

        t0 = get_ccc();
        for (i = 0; i < 50; i++) output_pcm_stereo_080(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l_asm, pcm_r_asm, 1152);
        t1 = get_ccc();
        uint32_t cyc_p3_s = (t1 - t0) / 50;

        output_pcm_monomix_c(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l, 1152);
        output_pcm_monomix_080(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l_asm, 1152);
        int cmp_mm = memcmp(pcm_l, pcm_l_asm, sizeof(pcm_l));

        t0 = get_ccc();
        for (i = 0; i < 50; i++) output_pcm_monomix_080(synth.pcm.samples[0], synth.pcm.samples[1], pcm_l_asm, 1152);
        t1 = get_ccc();
        uint32_t cyc_p3_m = (t1 - t0) / 50;

        printf(" P3 OutputPCM Stereo ASM (1152 smp) : %8lu cycles (vs %lu C, memcmp: %s)\n",
               (unsigned long)cyc_p3_s, (unsigned long)cyc_pcm_stereo, (cmp_sl == 0 && cmp_sr == 0) ? "PASS (0)" : "FAIL");
        printf(" P3 OutputPCM MonoMix ASM(1152 smp) : %8lu cycles (vs %lu C, memcmp: %s)\n",
               (unsigned long)cyc_p3_m, (unsigned long)cyc_pcm_mono, (cmp_mm == 0) ? "PASS (0)" : "FAIL");
        printf("====================================================================\n");
    }

    /* 6. Verify & Benchmark Full 32-Sample Slot synth_slot_080 vs mad_synth_frame */
    {
        static const mad_fixed_t D_ref[17][32] = {
            #define PRESHIFT(x) (MAD_F(x) << 2)
            #include "D.dat"
            #undef PRESHIFT
        };
        static mad_fixed_t pcm_slot[32];
        mad_synth_init(&synth);
        memset(&frame, 0, sizeof(frame));
        frame.header.layer = MAD_LAYER_I; /* ns = 12, but we only check slot 0 */
        frame.header.mode = MAD_MODE_SINGLE_CHANNEL;
        frame.header.samplerate = 44100;
        for (unsigned int sb = 0; sb < 32; sb++)
            frame.sbsample[0][0][sb] = (int32_t)(((sb * 37) - 512) << 18);

        mad_synth_frame(&synth, &frame);
        /* Slot 0 used phase=0 -> dct32 wrote to filter[0][0][0] and filter[0][1][0],
           Wait: after mad_synth_frame (ns=12), synth.filter[0] has slot 11!
           So we test synth_slot_080 on the exact same filter state at phase=11: */
        unsigned int ph = 11;
        unsigned int pe = ph & ~1;
        unsigned int po = ((ph - 1) & 0xf) | 1;
        mad_fixed_t (*fe)[8] = &synth.filter[0][0][ ph & 1][0];
        mad_fixed_t (*fx)[8] = &synth.filter[0][0][~ph & 1][0];
        mad_fixed_t (*fo)[8] = &synth.filter[0][1][~ph & 1][0];

        synth_slot_080(fe, fx, fo, D_ref, pe, po, pcm_slot);
        int cmp_slot = memcmp(&synth.pcm.samples[0][11 * 32], pcm_slot, sizeof(pcm_slot));

        t0 = get_ccc();
        for (i = 0; i < 100; i++) synth_slot_080(fe, fx, fo, D_ref, pe, po, pcm_slot);
        t1 = get_ccc();
        uint32_t cyc_slot = (t1 - t0) / 100;

        printf(" P1 synth_slot_080 (32 smp)         : %8lu cycles (x72 ~= %lu/frame, memcmp: %s)\n",
               (unsigned long)cyc_slot, (unsigned long)(cyc_slot * 72),
               (cmp_slot == 0) ? "PASS (0)" : "FAIL");
        {
            static mad_fixed_t pcm_mac[32];
            synth_slot_mac_080(fe, fx, fo, D_ref, pe, po, pcm_mac);
            int cmp_mac = memcmp(&synth.pcm.samples[0][11 * 32], pcm_mac, sizeof(pcm_mac));
            t0 = get_ccc();
            for (i = 0; i < 100; i++) synth_slot_mac_080(fe, fx, fo, D_ref, pe, po, pcm_mac);
            t1 = get_ccc();
            uint32_t cyc_mac = (t1 - t0) / 100;
            printf(" P1 synth_slot_mac (MAAC/MSAC)      : %8lu cycles (x72 ~= %lu/frame, memcmp: %s)\n",
                   (unsigned long)cyc_mac, (unsigned long)(cyc_mac * 72),
                   (cmp_mac == 0) ? "PASS (0)" : "FAIL");
            if (cmp_mac != 0) {
                for (i = 0; i < 6; i++) {
                    printf("   mac[%lu]: ref=%ld mac=%ld diff=%ld\n", (unsigned long)i,
                           (long)synth.pcm.samples[0][11 * 32 + i], (long)pcm_mac[i],
                           (long)(pcm_mac[i] - synth.pcm.samples[0][11 * 32 + i]));
                }
            }
        }
        if (cmp_slot != 0) {
            for (i = 0; i < 32; i++) {
                if (synth.pcm.samples[0][11 * 32 + i] != pcm_slot[i]) {
                    printf("   mismatch[%lu]: ref=%ld asm=%ld\n", (unsigned long)i,
                           (long)synth.pcm.samples[0][11 * 32 + i], (long)pcm_slot[i]);
                    if (i > 4) break;
                }
            }
        }
        printf("====================================================================\n");
    }
    return 0;
}
