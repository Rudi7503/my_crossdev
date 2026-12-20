; Huffman 9-bit direct lookup, flag generation only. No branch or fallback.
; Uses: a0 = input, a3 = table, d0 = index, d1 = word, d2 = shift, d3 = entry
; MUST NOT touch: d5, d6, d7, a5, a6, a7
        move.l  (a0)+,d1
        move.l  d1,d0
        moveq   #23,d2
        lsr.l   d2,d0
        add.l   d0,d0
        move.w  (a3,d0.l),d3
        cmpi.w  #-1,d3
