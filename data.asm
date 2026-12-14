# ==============================================================================
# File: src/data.asm (TV3)
# Mo ta: Khai bao duy nhat toan bo vung du lieu dung chung cho m = 3
# ==============================================================================
.data
.align 2
vars:       .word 13, 25, 3, 97, 0, 0, 0, 0    # a=13, b=25, c=3, d=97, e..h=0
code:       .space 512                         # vung chua ma may (toi da 128 lenh)

src_start:  .word 0                            # dia chi dau chuoi nguon
cursor:     .word 0                            # con tro ky tu hien tai
write_ptr:  .word 0                            # con tro ghi lenh tiep theo vao code
depth:      .word 0                            # so thanh ghi tam dang giu gia tri (d)
err_code:   .word 0                            # ma loi dau tien (0 = khong loi, 1..3)
err_col:    .word 0                            # cot loi dau tien (dem tu 1)
O1:         .word 0                            # co toi uu O1 (0 = tat, 1 = bat)

demo_list:  .word demo_1, demo_2, demo_3, demo_4, demo_5, demo_6

input:      .space 82                          # 80 ky tu + LF + NUL

# Chuoi giao dien (ASCII khong dau, dung dinh dang Bang 8 & 9)
str_prompt: .asciiz "> "
str_o1_on:  .asciiz "O1 = 1\n"
str_o1_off: .asciiz "O1 = 0\n"
str_eq:     .asciiz " = "
str_err_p1: .asciiz "Loi E"
str_err_p2: .asciiz " tai cot "
str_nl:     .asciiz "\n"

# Sau cau demo Bang 13 voi OP(3) = '<'
demo_1:     .asciiz "e = a + 5"
demo_2:     .asciiz "e = a + (b - 3)"
demo_3:     .asciiz "f = d - b - c"
demo_4:     .asciiz "g = a + b < d - 70"
demo_5:     .asciiz "h = (a < b) + (c < d) - 1"
demo_6:     .asciiz "e = e + 1"