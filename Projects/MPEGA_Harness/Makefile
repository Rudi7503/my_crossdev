PWD := $(shell pwd)
MPEGA_DIR := $(PWD)/../../../mpega_library_3
GCC_BIN := $(PWD)/../../Compilers/GCC-6.50-Latest/bin
VASM_BIN := $(PWD)/../../Compilers/vasm-2.0f/bin

CC := $(GCC_BIN)/m68k-amigaos-gcc
AS := $(VASM_BIN)/vasmm68k_mot
STRIP := $(GCC_BIN)/m68k-amigaos-strip

CPP_OPTS := -I$(MPEGA_DIR)/mad -I$(MPEGA_DIR)/include_aros -DHAVE_CONFIG_H -DNDEBUG -Wundef -DFPM_64BIT -DOPT_ACCURACY
CC_OPTS := -O2 -m68881 -ffast-math -fomit-frame-pointer -fno-strict-aliasing -noixemul -m68020
AS_FLAGS := -Fhunk -m68080 -opt-speed -spaces

MAD_SRCS := \
	$(MPEGA_DIR)/mad/fixed.c \
	$(MPEGA_DIR)/mad/bit.c \
	$(MPEGA_DIR)/mad/timer.c \
	$(MPEGA_DIR)/mad/crc.c \
	$(MPEGA_DIR)/mad/stream.c \
	$(MPEGA_DIR)/mad/frame.c \
	$(MPEGA_DIR)/mad/synth.c \
	$(MPEGA_DIR)/mad/layer12.c \
	$(MPEGA_DIR)/mad/layer3.c \
	$(MPEGA_DIR)/mad/huffman.c

MAD_OBJS := $(patsubst $(MPEGA_DIR)/mad/%.c,obj_mad_%.o,$(MAD_SRCS))

all: MPEGAHarness

obj_mad_%.o: $(MPEGA_DIR)/mad/%.c
	$(CC) $(CPP_OPTS) $(CC_OPTS) -c $< -o $@

obj_mad_layer3.o: $(MPEGA_DIR)/mad/layer3.c
	$(CC) $(CPP_OPTS) $(CC_OPTS) -DOPT_INLINE_BITS -c $< -o $@

obj_mad_layer12.o: $(MPEGA_DIR)/mad/layer12.c
	$(CC) $(CPP_OPTS) $(CC_OPTS) -Os -c $< -o $@

main.o: main.c test_mp3.h
	$(CC) $(CPP_OPTS) $(CC_OPTS) -c $< -o $@

ccc.o: ccc.s
	$(AS) $(AS_FLAGS) -o $@ $<

p1_synth.o: p1_synth.s
	$(AS) $(AS_FLAGS) -o $@ $<

synth_080.o: synth_080.s
	$(AS) $(AS_FLAGS) -o $@ $<

synth_mac_080.o: synth_mac_080.s
	$(AS) $(AS_FLAGS) -o $@ $<

p2_imdct.o: p2_imdct.s
	$(AS) $(AS_FLAGS) -o $@ $<

p3_pcm.o: p3_pcm.s
	$(AS) $(AS_FLAGS) -o $@ $<

MPEGAHarness: main.o ccc.o p1_synth.o synth_080.o synth_mac_080.o p2_imdct.o p3_pcm.o $(MAD_OBJS)
	$(CC) -noixemul -m68020 -o $@ main.o ccc.o p1_synth.o synth_080.o synth_mac_080.o p2_imdct.o p3_pcm.o $(MAD_OBJS)
	$(STRIP) --strip-unneeded --remove-section .comment $@

clean:
	rm -f *.o MPEGAHarness

.PHONY: all clean
