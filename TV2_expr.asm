.text
# expr: xu ly phep & giua cac sum.
# Vao: cursor, depth va write_ptr.
# Ra: $v0 = 0 neu thanh cong, loi xu ly qua set_error.
# Doi: $a0..$a3, $v0, $v1, $t0..$t7, cursor, depth, write_ptr.
# Stack 8 byte: luu $ra tai 4($sp).
expr:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    jal   sum
    bne   $v0, $zero, expr_done
expr_loop:
    jal   peek
    li    $t0, 38           # ASCII cua &
    bne   $v0, $t0, expr_ok
    lw    $t0, cursor
    addiu $t0, $t0, 1
    sw    $t0, cursor
    jal   sum
    bne   $v0, $zero, expr_done
    li    $a0, 38
    jal   gen_op
    j     expr_loop
expr_ok:
    move  $v0, $zero
expr_done:
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra
