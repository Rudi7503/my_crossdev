        ifnd W2_MAC
W2_MAC equ 1
W2_RUN macro
        lea scratch_a,a2
        lea scratch_b,a3
        lea scratch_c,a4
        moveq #16,d0
.loop\@:
	unpack1632	(a3),e8:e9
	unpack1632	(a2)+,e4:e5
	unpack1632	8(a3),e10:e11
	unpack1632	(a2)+,e12:e13
	pavgb	e4,e8,e8
	pavgb	e5,e9,e9
	unpack1632	(a4)+,e6:e7
	pavgb	e12,e10,e10
	pavgb	e13,e11,e11
	unpack1632	(a4)+,e14:e15
	paddusb	e6,e8,e8
	paddusb	e7,e9,e9
	paddusb	e14,e10,e10
	paddusb	e15,e11,e11
	dc.w	$fedb,$0107
	dc.w	$fedb,$2307
        subq.l #1,d0
        bne.b .loop\@
        endm
        endif
        W2_RUN
