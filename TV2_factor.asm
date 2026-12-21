.text
# factor: xu ly bien, hang so hoac bieu thuc trong ngoac.
# Vao: cursor, depth va write_ptr.
# Ra: $v0 = 0 neu thanh cong, bao loi E1, E2, E3 qua set_error.
# Doi: $a0..$a3, $v0, $v1, $t0..$t7, cursor, depth, write_ptr.
# Stack 8 byte: luu $ra tai 4($sp).
factor:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    jal   peek
    li    $t0, 40
    beq   $v0, $t0, factor_paren
    addiu $t1, $v0, -97
    sltiu $t2, $t1, 8
    bne   $t2, $zero, factor_var
    addiu $t1, $v0, -48
    sltiu $t2, $t1, 10
    beq   $t2, $zero, factor_syntax
    lw    $t0, depth
    sltiu $t0, $t0, 8
    beq   $t0, $zero, factor_full
    jal   read_number
    bne   $v0, $zero, factor_done
    move  $a0, $v1
    jal   gen_const
    j     factor_done
factor_var:
    move  $a0, $t1
    jal   gen_var
    bne   $v0, $zero, factor_full
    j     factor_advance
factor_paren:
    lw    $t0, cursor
    addiu $t0, $t0, 1
    sw    $t0, cursor
    jal   expr
    bne   $v0, $zero, factor_done
    jal   peek
    li    $t0, 41
    bne   $v0, $t0, factor_syntax
factor_advance:
    lw    $t0, cursor
    addiu $t0, $t0, 1
    sw    $t0, cursor
    move  $v0, $zero
    j     factor_done
factor_syntax:
    li    $a0, 1
    j     factor_error
factor_full:
    li    $a0, 3
factor_error:
    lw    $a1, cursor
    jal   set_error
factor_done:
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra
