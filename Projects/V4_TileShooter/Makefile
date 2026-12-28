VASM = /home/papa/Vampire_V4/ApolloCrossDev/Compilers/vasm-2.0f/bin/vasmm68k_mot
VLINK = /home/papa/Vampire_V4/ApolloCrossDev/Compilers/GCC-6.50-Dev/bin/vlink
VASMFLAGS = -quiet -m68080 -Fhunk

OBJS = main.o display.o blitter24.o tilemap24.o parallax24.o input.o enemies.o audio16.o finale2.o

all: V4_TileShooter

%.o: %.s
	$(VASM) $(VASMFLAGS) -o $@ $<

V4_TileShooter: $(OBJS)
	$(VLINK) -bamigahunk -s -o $@ $(OBJS)

clean:
	rm -f $(OBJS) V4_TileShooter
