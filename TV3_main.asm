# ==============================================================================
# TV3 - giao dien chuong trinh (Muc 3.4)
#   - In "> ", doc mot dong
#   - Dong trong  -> thoat
#   - "!"         -> bat/tat O1
#   - "#"         -> chay 6 cau demo (Bang 13)
#   - Con lai     -> bien dich, in ma may, chay ma, in ket qua (hoac bao loi)
# ==============================================================================

# ----- Phan .data cua TV3 (dan vao .data cua file ghep) -----------------------
# vars_init:  .word 10, 25, 3, 100, 0, 0, 0, 0
# opt_o1:     .word 0
# err_sp:     .word 0
# str_start:  .word 0
# line_buf:   .space 84
# demo1:      .asciiz "e = a + 5"
# demo2:      .asciiz "e = a + (b - 3)"
# demo3:      .asciiz "f = d - b - c"
# demo4:      .asciiz "g = a + b & d - 70"
# demo5:      .asciiz "h = (a & b) + (c & d) - 1"
# demo6:      .asciiz "e = e + 1"
# .align 2
# demo_list:  .word demo1, demo2, demo3, demo4, demo5, demo6
# str_prompt: .asciiz "> "
# str_eq:     .asciiz " = "
# str_o1_0:   .asciiz "O1 = 0\n"
# str_o1_1:   .asciiz "O1 = 1\n"
# str_err1:   .asciiz "Loi E"
# str_err2:   .asciiz " tai cot "

# ------------------------------------------------------------------------------
# main: vong lap giao dien
# ------------------------------------------------------------------------------
main:
main_loop:
    la   $a0, str_prompt        # in "> "
    li   $v0, 4
    syscall

    la   $a0, line_buf          # doc mot dong (toi da 80 ky tu)
    li   $a1, 82
    li   $v0, 8
    syscall

    lbu  $t1, line_buf          # xet ky tu dau tien
    beq  $t1, $zero, main_exit  # dong trong -> thoat
    li   $t2, 10
    beq  $t1, $t2, main_exit
    li   $t2, '!'
    beq  $t1, $t2, main_toggle_o1
    li   $t2, '#'
    beq  $t1, $t2, main_run_demo

    la   $a0, line_buf          # cau gan binh thuong
    jal  process_stmt
    j    main_loop

main_toggle_o1:
    lw   $t0, opt_o1
    xori $t0, $t0, 1            # 0 -> 1, 1 -> 0
    sw   $t0, opt_o1
    la   $a0, str_o1_0
    beq  $t0, $zero, main_print_o1
    la   $a0, str_o1_1
main_print_o1:
    li   $v0, 4
    syscall
    j    main_loop

main_run_demo:
    # Tra cac bien ve gia tri ban dau
    la   $t0, vars_init
    la   $t1, vars
    li   $t2, 8
main_reset:
    lw   $t3, 0($t0)
    sw   $t3, 0($t1)
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, -1
    bne  $t2, $zero, main_reset

    # Chay lan luot 6 cau ($s3 = con tro danh sach, $s4 = so cau con lai)
    la   $s3, demo_list
    li   $s4, 6
main_demo_loop:
    lw   $a0, 0($s3)            # in cau demo
    li   $v0, 4
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall

    lw   $a0, 0($s3)            # bien dich + chay
    jal  process_stmt

    addi $s3, $s3, 4
    addi $s4, $s4, -1
    bne  $s4, $zero, main_demo_loop
    j    main_loop

main_exit:
    li   $v0, 10
    syscall

# ------------------------------------------------------------------------------
# process_stmt: goi compile; neu dung thi in ma may, chay ma, in "x = gia tri"
#               neu sai thi in "Loi E<ma> tai cot <cot>"
# Tham so:  $a0 = dia chi chuoi nguon
# Ket qua:  khong
# Thay doi: $a0..$a3, $v0, $v1, $t0..$t9, $s0..$s2
# ------------------------------------------------------------------------------
process_stmt:
    addi $sp, $sp, -8           # 0($sp) = $ra, 4($sp) = chi so bien
    sw   $ra, 0($sp)

    jal  compile
    bne  $v0, $zero, ps_err
    sw   $v1, 4($sp)

    # In ma may, moi lenh mot dong (hex)
    la   $t0, code
ps_print:
    bge  $t0, $s1, ps_run
    lw   $a0, 0($t0)
    li   $v0, 34
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
    addi $t0, $t0, 4
    j    ps_print

ps_run:
    la   $a0, vars              # $a0 = dia chi vars
    la   $t9, code              # $t9 = dia chi code
    jalr $t9
    move $t0, $v0               # ket qua

    lw   $a0, 4($sp)            # in ten bien
    addi $a0, $a0, 97
    li   $v0, 11
    syscall
    la   $a0, str_eq            # in " = "
    li   $v0, 4
    syscall
    move $a0, $t0               # in gia tri
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
    j    ps_done

ps_err:
    move $t0, $v0               # ma loi
    move $t1, $v1               # cot loi
    la   $a0, str_err1          # "Loi E"
    li   $v0, 4
    syscall
    move $a0, $t0
    li   $v0, 1
    syscall
    la   $a0, str_err2          # " tai cot "
    li   $v0, 4
    syscall
    move $a0, $t1
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall

ps_done:
    lw   $ra, 0($sp)
    addi $sp, $sp, 8
    jr   $ra
