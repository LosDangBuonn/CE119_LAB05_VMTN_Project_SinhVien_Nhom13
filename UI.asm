# ==============================================================================
# File: src/ui.asm (TV3)
# Thu tuc: main, run_line, demo, print_result, print_error
# ==============================================================================
.text
.globl main

# ------------------------------------------------------------------------------
# main
# Muc dich : Vong lap doc dong lenh, xu ly '!', '#', dong trong va cau gan
# Thay doi : $t0..$t2, $a0, $a1, $v0, O1
# ------------------------------------------------------------------------------
main:
main_loop:
    la      $a0, str_prompt
    li      $v0, 4
    syscall

    la      $a0, input
    li      $a1, 82
    li      $v0, 8
    syscall

    # Bo dau cach dau dong de nhan dien dong trong, '!', '#'
    la      $t0, input
main_skip_sp:
    lbu     $t1, 0($t0)
    li      $t2, 32                       # ' '
    bne     $t1, $t2, main_dispatch
    addi    $t0, $t0, 1
    j       main_skip_sp

main_dispatch:
    beq     $t1, $zero, main_exit         # NUL
    li      $t2, 10                       # LF
    beq     $t1, $t2, main_exit
    li      $t2, 13                       # CR
    beq     $t1, $t2, main_exit

    li      $t2, 33                       # '!'
    beq     $t1, $t2, main_toggle_o1
    li      $t2, 35                       # '#'
    beq     $t1, $t2, main_run_demo

    # Cau gan thong thuong -> truyen dia chi goc cua input
    la      $a0, input
    jal     run_line
    j       main_loop

main_toggle_o1:
    lw      $t0, O1
    xori    $t0, $t0, 1
    sw      $t0, O1
    beq     $t0, $zero, main_o1_off
    la      $a0, str_o1_on
    li      $v0, 4
    syscall
    j       main_loop

main_o1_off:
    la      $a0, str_o1_off
    li      $v0, 4
    syscall
    j       main_loop

main_run_demo:
    jal     demo
    j       main_loop

main_exit:
    li      $v0, 10
    syscall

# ------------------------------------------------------------------------------
# run_line
# Muc dich : Goi compile; neu dung -> in ma, chay ma, in ket qua; neu sai -> in loi
# Dau vao  : $a0 = dia chi chuoi cau gan
# Dau ra   : Khong
# Thay doi : $a0..$a3, $v0, $v1, $t0..$t9
# Frame    : 8 byte (4($sp) = $ra, 0($sp) = k)
# ------------------------------------------------------------------------------
run_line:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)

    jal     compile
    bne     $v0, $zero, run_line_err

    # Nhanh dung: luu k truoc khi goi print_code va run_code
    sw      $v1, 0($sp)

    la      $a0, code
    lw      $a1, write_ptr
    jal     print_code                    # TV4 (ban TC2 doi thanh tc_walk)

    jal     run_code                      # TV4 -> tra ket qua tinh toan o $v0
    move    $a1, $v0                      # chuyen ket qua sang $a1 truoc syscall
    lw      $a0, 0($sp)
    jal     print_result
    j       run_line_done

run_line_err:
    lw      $a0, err_code
    lw      $a1, err_col
    jal     print_error

run_line_done:
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra

# ------------------------------------------------------------------------------
# demo
# Muc dich : In va chay lan luot 6 cau mau trong Bang 13, giu gia tri vars
# Dau vao  : demo_list trong .data
# Dau ra   : Khong
# Thay doi : $t0, $t1, $a0, $v0
# Frame    : 12 byte (8($sp) = $ra, 4($sp) = i, 0($sp) = dia chi chuoi hien tai)
# ------------------------------------------------------------------------------
demo:
    addi    $sp, $sp, -12
    sw      $ra, 8($sp)
    sw      $zero, 4($sp)                 # i = 0

demo_loop:
    lw      $t0, 4($sp)
    li      $t1, 6
    bge     $t0, $t1, demo_done

    sll     $t0, $t0, 2
    la      $t1, demo_list
    addu    $t1, $t1, $t0
    lw      $t0, 0($t1)                   # dia chi chuoi demo_i
    sw      $t0, 0($sp)

    # In cau nguon + xuong dong
    move    $a0, $t0
    li      $v0, 4
    syscall
    la      $a0, str_nl
    li      $v0, 4
    syscall

    # Bien dich va chay cau hien tai
    lw      $a0, 0($sp)
    jal     run_line

    lw      $t0, 4($sp)
    addi    $t0, $t0, 1
    sw      $t0, 4($sp)
    j       demo_loop

demo_done:
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12
    jr      $ra

# ------------------------------------------------------------------------------
# print_result
# Muc dich : In ten bien va gia tri thap phan, vi du: e = 35
# Dau vao  : $a0 = k (0..7), $a1 = ket qua so nguyen
# Dau ra   : Khong
# Thay doi : $t0, $a0, $v0
# Frame    : 0 byte (thu tuc la)
# ------------------------------------------------------------------------------
print_result:
    move    $t0, $a1                      # giu ket qua truoc khi dung syscall

    addi    $a0, $a0, 97                  # 'a' + k
    li      $v0, 11
    syscall

    la      $a0, str_eq
    li      $v0, 4
    syscall

    move    $a0, $t0
    li      $v0, 1
    syscall

    la      $a0, str_nl
    li      $v0, 4
    syscall
    jr      $ra

# ------------------------------------------------------------------------------
# print_error
# Muc dich : In dong bao loi dung dinh dang "Loi E<ma> tai cot <cot>"
# Dau vao  : $a0 = ma loi, $a1 = so cot
# Dau ra   : Khong
# Thay doi : $t0, $t1, $a0, $v0
# Frame    : 0 byte (thu tuc la)
# ------------------------------------------------------------------------------
print_error:
    move    $t0, $a0
    move    $t1, $a1

    la      $a0, str_err_p1
    li      $v0, 4
    syscall

    move    $a0, $t0
    li      $v0, 1
    syscall

    la      $a0, str_err_p2
    li      $v0, 4
    syscall

    move    $a0, $t1
    li      $v0, 1
    syscall

    la      $a0, str_nl
    li      $v0, 4
    syscall
    jr      $ra