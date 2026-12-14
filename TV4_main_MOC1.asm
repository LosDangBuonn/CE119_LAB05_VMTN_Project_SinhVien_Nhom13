.text
.globl main
# main: sinh ma X1 e = a + (b - 3), in hex, chay, in ket qua 35. Khong tra ve (syscall 10). Doi $a0, $a1, $t0, $v0. Dat depth = 0, write_ptr = &code.
main:
    sw    $zero, depth
    la    $t0, code
    sw    $t0, write_ptr
    li    $a0, 0
    jal   gen_var
    li    $a0, 1
    jal   gen_var
    li    $a0, 3
    jal   gen_const
    li    $a0, 45                # '-'
    jal   gen_op
    li    $a0, 43                # '+'
    jal   gen_op
    li    $a0, 4                 # k = 4 (bien e)
    jal   gen_end
    la    $a0, code
    lw    $a1, write_ptr
    jal   print_code
    jal   run_code
    move  $a0, $v0
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall
    li    $v0, 10
    syscall
# print_code: $a0 = &code, $a1 = dia chi sau lenh cuoi, in moi word 1 dong hex. Doi $a0, $v0, $t0, $t1.
print_code:
    move  $t0, $a0
    move  $t1, $a1
print_code_loop:
    beq   $t0, $t1, print_code_done
    lw    $a0, 0($t0)
    li    $v0, 34
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall
    addiu $t0, $t0, 4
    j     print_code_loop
print_code_done:
    jr    $ra
# run_code: goi vung code bang jalr, $v0 = gia tri ma sinh ra tra ve. Doi $a0, $t9, $v0. Giu $ra trong frame.
run_code:
    addiu $sp, $sp, -4
    sw    $ra, 0($sp)
    la    $a0, vars
    la    $t9, code
    jalr  $t9
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra
