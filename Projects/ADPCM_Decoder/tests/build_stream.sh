#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
p=${PREFIX:-/home/papa/Vampire_V4/ApolloCrossDev/Compilers/GCC-6.50-Latest}
b=tests/auto-build/a51
mkdir -p "$b"
asm() {
    "$p/bin/vasmm68k_mot" -quiet -Fhunk -kick1hunks -m68080 -opt-speed -o "$2" "$1"
}
cc() {
    "$p/bin/m68k-amigaos-gcc" -O2 -m68020 -m68881 -ffast-math -fomit-frame-pointer -noixemul \
        -I"$p/m68k-amigaos/ndk32-include/Include_H" -I"$p/m68k-amigaos/sys-include" -Itests "$@" -lm
}
objects=()
for f in decoder*.s; do
    obj="$b/${f%.s}.o"
    asm "$f" "$obj"
    objects+=("$obj")
done
asm tests/snapshot.s "$b/snapshot.o"
asm tests/uart_asm.s "$b/uart_asm.o"
cc ADPCM_Decoder.c "${objects[@]}" -o "$b/ad51play"
for t in golden_all golden_test repeat_test repeat_hybrid repeat2 repeat3 repeat5 repeat6; do
    cc "tests/$t.c" "${objects[@]}" "$b/uart_asm.o" -o "$b/ad51$t"
done
for n in 2048 3840 7680; do
    cc -DSTREAM_BENCH -DSTREAM_BUF_SIZE="$n" tests/stream_test.c "${objects[@]}" "$b/snapshot.o" -o "$b/ad51bench$n"
done
