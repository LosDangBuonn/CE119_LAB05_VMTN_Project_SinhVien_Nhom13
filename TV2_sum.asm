.text
# sum: xu ly cac phep cong va tru tu trai sang phai.
# Vao: cursor, depth va write_ptr.
# Ra: $v0 = 0 neu thanh cong, loi xu ly qua set_error.
# Doi: $a0..$a3, $v0, $v1, $t0..$t7, cursor, depth, write_ptr.
# Stack 8 byte: luu $ra tai 4($sp), toan tu tai 0($sp).
sum:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    jal   factor
    bne   $v0, $zero, sum_done
sum_loop:
    jal   peek
    li    $t0, 43
    beq   $v0, $t0, sum_next
    li    $t0, 45
    bne   $v0, $t0, sum_ok
sum_next:
    sw    $v0, 0($sp)       # giu dau qua loi goi factor
    lw    $t0, cursor
    addiu $t0, $t0, 1
    sw    $t0, cursor
    jal   factor
    bne   $v0, $zero, sum_done
    lw    $a0, 0($sp)
    jal   gen_op
    j     sum_loop
sum_ok:
    move  $v0, $zero
sum_done:
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra
