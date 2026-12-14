# ==============================================================================
# File: TV3_data.asm (Moc 1 - m = 3)
# ==============================================================================
.data
.align 2
vars:       .word 13, 25, 3, 97, 0, 0, 0, 0    # a=13, b=25, c=3, d=97, e..h=0
code:       .space 512                         # vung chua ma may (toi da 128 lenh)
write_ptr:  .word 0                            # con tro ghi lenh tiep theo
depth:      .word 0                            # so thanh ghi tam dang dung (d)