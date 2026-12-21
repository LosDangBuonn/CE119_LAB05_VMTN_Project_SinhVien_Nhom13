.text
# gen_const: sinh lenh addi nap hang so vao TR(d).
# Vao: $a0 = n (0..32767).
# Ra: $v0 = 0 neu thanh cong, 3 neu het thanh ghi.
# Doi: $a0..$a3, $v0, $t0, $t1, $t4..$t7.
gen_const:
    move  $a3, $a0
    li    $a0, 8
    move  $a1, $zero

# Phan chung: enc_i(op, rs, rt, imm), roi emit(word).
load_i:
    lw    $t0, depth
    sltiu $t1, $t0, 8
    beq   $t1, $zero, load_full
    addiu $a2, $t0, 8       # m=0: TR(d) = 8 + d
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
load_full:
    li    $v0, 3
    jr    $ra
