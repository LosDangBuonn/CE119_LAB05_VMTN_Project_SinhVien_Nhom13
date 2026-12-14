.text
# gen_var: $a0 = k (0..7), $v0 = 0 hoac 3 (E3). Doi $a0-$a3, $v0-$v1, $t0-$t9.
gen_var:
    sll   $a3, $a0, 2
    li    $a0, 35
    li    $a1, 4
    j     tv2_load_i

# gen_const: $a0 = n (0..32767), $v0 = 0 hoac 3 (E3). Doi $a0-$a3, $v0-$v1, $t0-$t9.
gen_const:
    move  $a3, $a0
    li    $a0, 8
    move  $a1, $zero

# Phan chung: ma hoa va ghi mot lenh I.
tv2_load_i:
    lw    $t0, depth
    sltiu $t1, $t0, 8
    beq   $t1, $zero, tv2_load_full
    li    $a2, 15
    subu  $a2, $a2, $t0    # m = 3 nen TR(d) = 15 - d
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    sw    $t0, 0($sp)
    jal   enc_i
    move  $a0, $v0
    jal   emit
    lw    $t0, 0($sp)
    addiu $t0, $t0, 1
    sw    $t0, depth
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    move  $v0, $zero
    jr    $ra

tv2_load_full:
    li    $v0, 3
    jr    $ra
