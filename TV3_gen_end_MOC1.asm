# ==============================================================================
# File: TV3_gen_end.asm (Moc 1 - m = 3)
# Muc dich : Sinh 3 lenh cuoi: sw TR(0), 4k($a0); add $v0, TR(0), $zero; jr $ra
# Dau vao  : $a0 = k (chi so bien dich 0..7; vi du e = 4)
# Dau ra   : $v0 = 0
# Thay doi : $t0, $a0..$a3, $v0 (khong doi depth; TR(0) = 15 = $t7 voi m = 3)
# ==============================================================================
.text

gen_end:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $a0, 0($sp)

    # 1) sw $t7, 4k($a0) -> op=43, rs=4 ($a0), rt=15 ($t7), imm=4*k
    li      $a0, 43
    li      $a1, 4
    li      $a2, 15
    lw      $t0, 0($sp)
    sll     $a3, $t0, 2
    jal     enc_i
    move    $a0, $v0
    jal     emit

    # 2) add $v0, $t7, $zero -> rs=15 ($t7), rt=0, rd=2 ($v0), funct=0x20
    li      $a0, 15
    li      $a1, 0
    li      $a2, 2
    li      $a3, 0x20
    jal     enc_r
    move    $a0, $v0
    jal     emit

    # 3) jr $ra -> rs=31 ($ra), rt=0, rd=0, funct=0x08
    li      $a0, 31
    li      $a1, 0
    li      $a2, 0
    li      $a3, 0x08
    jal     enc_r
    move    $a0, $v0
    jal     emit

    li      $v0, 0
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra