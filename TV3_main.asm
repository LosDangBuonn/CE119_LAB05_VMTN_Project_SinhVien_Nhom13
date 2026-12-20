# ==============================================================================
# File: TV3_main.asm (m = 0)
# Phu trach: Khai bao .data chung va giao dien chuong trinh (Muc 3.4)
#   - In "> ", doc mot dong toi da 80 ky tu
#   - Dong trong -> thoat (syscall 10)
#   - "!"        -> bat/tat bien O1, in O1 = 1 hoac O1 = 0
#   - "#"        -> chay 6 cau demo Bang 13 (OP = &)
#   - Cau gan    -> compile, in ma may hex, chay vung code, in ket qua / bao loi
# ==============================================================================

.data
.align 2
vars:       .word 10, 25, 3, 100, 0, 0, 0, 0    # a=10, b=25, c=3, d=100, e..h=0 (m=0)
code:       .space 512                          # vung chua ma may (toi da 128 lenh)
write_ptr:  .word 0                             # con tro ghi lenh tiep theo (TV1)
depth:      .word 0                             # so thanh ghi tam dang dung d (TV1, TV2)
cursor:     .word 0                             # con tro doc chuoi nguon (TV2, TV3)
O1:         .word 0                             # co toi uu O1: 0=tat, 1=bat (TV1, TV3)
str_start:  .word 0                             # dia chi dau chuoi de tinh cot loi (TV3)
err_col:    .word 0                             # cot bao loi dem tu 1 (TV3)
vars_init:  .word 10, 25, 3, 100, 0, 0, 0, 0    # gia tri ban dau cho lenh demo #
line_buf:   .space 84                           # bo dem nhap dong (toi da 80 ky tu)

demo1:      .asciiz "e = a + 5"
demo2:      .asciiz "e = a + (b - 3)"
demo3:      .asciiz "f = d - b - c"
demo4:      .asciiz "g = a + b & d - 70"
demo5:      .asciiz "h = (a & b) + (c & d) - 1"
demo6:      .asciiz "e = e + 1"

.align 2
demo_list:  .word demo1, demo2, demo3, demo4, demo5, demo6

str_prompt: .asciiz "> "
str_eq:     .asciiz " = "
str_o1_0:   .asciiz "O1 = 0\n"
str_o1_1:   .asciiz "O1 = 1\n"
str_err1:   .asciiz "Loi E"
str_err2:   .asciiz " tai cot "

.text
.globl main

# ------------------------------------------------------------------------------
# main: vong lap giao dien tuong tac voi nguoi dung
# Tham so:  khong
# Ket qua:  khong (ket thuc bang syscall 10)
# Thay doi: $a0, $a1, $v0, $v1, $t0..$t9, $s0, $s1
# ------------------------------------------------------------------------------
main:
main_loop:
    la    $a0, str_prompt       # in "> "
    li    $v0, 4
    syscall

    la    $a0, line_buf         # doc mot dong toi da 80 ky tu
    li    $a1, 82
    li    $v0, 8
    syscall

    lbu   $t1, line_buf         # xet ky tu dau dong
    beq   $t1, $zero, main_exit # dong trong -> thoat
    li    $t2, 10               # '\n' -> thoat
    beq   $t1, $t2, main_exit
    li    $t2, 13               # '\r' -> thoat
    beq   $t1, $t2, main_exit
    li    $t2, 33               # '!' -> bat/tat O1
    beq   $t1, $t2, main_toggle_o1
    li    $t2, 35               # '#' -> chay 6 cau demo
    beq   $t1, $t2, main_run_demo

    la    $a0, line_buf         # cau gan binh thuong
    jal   process_stmt
    j     main_loop

main_toggle_o1:
    lw    $t0, O1
    xori  $t0, $t0, 1           # dao 0 <-> 1
    sw    $t0, O1
    la    $a0, str_o1_0
    beq   $t0, $zero, main_print_o1
    la    $a0, str_o1_1
main_print_o1:
    li    $v0, 4
    syscall
    j     main_loop

main_run_demo:
    # Khoi phuc vars ve gia tri ban dau truoc khi chay 6 cau demo
    la    $t0, vars_init
    la    $t1, vars
    li    $t2, 8
main_reset:
    lw    $t3, 0($t0)
    sw    $t3, 0($t1)
    addiu $t0, $t0, 4
    addiu $t1, $t1, 4
    addiu $t2, $t2, -1
    bne   $t2, $zero, main_reset

    la    $s0, demo_list        # $s0 = con tro mang demo_list
    li    $s1, 6                # $s1 = so cau demo con lai
main_demo_loop:
    lw    $a0, 0($s0)           # in cau nguon demo
    li    $v0, 4
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

    lw    $a0, 0($s0)           # bien dich va chay cau demo
    jal   process_stmt

    addiu $s0, $s0, 4
    addiu $s1, $s1, -1
    bne   $s1, $zero, main_demo_loop
    j     main_loop

main_exit:
    li    $v0, 10
    syscall

# ------------------------------------------------------------------------------
# process_stmt: bien dich 1 cau; neu dung thi in hex + chay + in ket qua;
#               neu sai thi in "Loi E<ma> tai cot <cot>"
# Tham so:  $a0 = dia chi chuoi nguon
# Ket qua:  khong
# Thay doi: $a0..$a3, $v0, $v1, $t0..$t9
# ------------------------------------------------------------------------------
process_stmt:
    addiu $sp, $sp, -8          # 4($sp) = $ra, 0($sp) = chi so bien k
    sw    $ra, 4($sp)

    jal   compile
    bne   $v0, $zero, ps_err
    sw    $v1, 0($sp)

    # In ma may tu code den write_ptr (moi lenh 1 dong hex)
    la    $t0, code
    lw    $t1, write_ptr
ps_print:
    bge   $t0, $t1, ps_run
    lw    $a0, 0($t0)
    li    $v0, 34
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall
    addiu $t0, $t0, 4
    j     ps_print

ps_run:
    la    $a0, vars             # $a0 = dia chi bang bien vars
    la    $t9, code             # $t9 = dia chi vung code
    jalr  $t9
    move  $t0, $v0              # ket qua vua tinh

    lw    $a0, 0($sp)           # in ten bien ('a' + k)
    addiu $a0, $a0, 97
    li    $v0, 11
    syscall
    la    $a0, str_eq           # in " = "
    li    $v0, 4
    syscall
    move  $a0, $t0              # in gia tri
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall
    j     ps_done

ps_err:
    move  $t0, $v0              # ma loi (1..3)
    move  $t1, $v1              # cot loi (tu 1)
    la    $a0, str_err1         # "Loi E"
    li    $v0, 4
    syscall
    move  $a0, $t0
    li    $v0, 1
    syscall
    la    $a0, str_err2         # " tai cot "
    li    $v0, 4
    syscall
    move  $a0, $t1
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

ps_done:
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra
