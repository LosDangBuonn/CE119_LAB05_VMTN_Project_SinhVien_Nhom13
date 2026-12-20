enc_r:
	andi $t7, $a0, 0x1F
	sll $t7, $t7,21
	andi $t6,$a1,0x1F
	sll $t6, $t6,16
	andi $t5,$a2,0x1F
	sll $t5,$t5, 11
	andi $t4, $a3, 0x3F
	addi $v0, $zero, 0
	or $v0, $t4, $t5
	or $v0, $v0, $t7
	or $v0,$v0,$t6
	jr $ra
enc_i:
	andi $t7,$a0, 0x3F
	sll $t7,$t7, 26
	andi $t6,$a1,0x1F
	sll $t6,$t6,21
	andi $t5, $a2,0x1F
	sll $t5,$t5,16 
	andi $t4, $a3,0xFFFF
	or $v0, $t4, $t5
	or $v0, $v0, $t7
	or $v0,$v0,$t6
	jr $ra
emit:
	la $t0, write_ptr
	lw $t1, 0($t0)
	sw $a0, 0($t1)
	addiu $t1,$t1,4
	sw $t1, 0($t0)
	jr $ra
gen_op:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    sw    $a0, 0($sp)

    jal   try_O1
    bne   $v0, $zero, gen_op_dec_depth

    lw    $a0, 0($sp)
    addiu $t0, $zero, 43
    beq   $a0, $t0, gen_op_add
    addiu $t0, $zero, 45
    beq   $a0, $t0, gen_op_sub
    addiu $a3, $zero, 0x24           # '&' -> and (funct = 0x24)
    j     gen_op_build

gen_op_add:
    addiu $a3, $zero, 0x20
    j     gen_op_build

gen_op_sub:
    addiu $a3, $zero, 0x22

gen_op_build:
    la    $t0, depth
    lw    $t1, 0($t0)
    addiu $a0, $t1, 6                # rs = TR(d - 2) = d + 6
    addiu $a1, $t1, 7                # rt = TR(d - 1) = d + 7
    addu  $a2, $a0, $zero            # rd = rs

    jal   enc_r
    addu  $a0, $v0, $zero
    jal   emit

gen_op_dec_depth:
    la    $t0, depth
    lw    $t1, 0($t0)
    addiu $t1, $t1, -1
    sw    $t1, 0($t0)

    addu  $v0, $zero, $zero
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra
try_O1:
    addiu $sp, $sp, -4
    sw    $ra, 0($sp)

    # 1) Kiem tra co O1 dang bat (!= 0)
    lw    $t0, O1
    beq   $t0, $zero, try_O1_fail

    # 2) Chi toi uu phep '+' (43) hoac '-' (45)
    addiu $t0, $zero, 43
    beq   $a0, $t0, try_O1_op_ok
    addiu $t0, $zero, 45
    bne   $a0, $t0, try_O1_fail

try_O1_op_ok:
    # 3) Kiem tra write_ptr > &code (da co it nhat 1 lenh)
    lw    $t1, write_ptr
    la    $t0, code
    sltu  $t2, $t0, $t1
    beq   $t2, $zero, try_O1_fail

    # 4) Doc lenh cuoi tai write_ptr - 4 va kiem tra op, rs, rt
    lw    $t2, -4($t1)

    srl   $t3, $t2, 26
    addiu $t0, $zero, 8
    bne   $t3, $t0, try_O1_fail      # op phai la 8 (addi)

    srl   $t3, $t2, 21
    andi  $t3, $t3, 0x1F
    bne   $t3, $zero, try_O1_fail    # rs phai la 0 ($zero)

    srl   $t3, $t2, 16
    andi  $t3, $t3, 0x1F
    lw    $t0, depth                 # $t0 = d
    addiu $t4, $t0, 7                # $t4 = TR(d - 1) = d + 7
    bne   $t3, $t4, try_O1_fail      # rt phai trung dinh stack thanh ghi

    # 5) Tach hang so n va doi dau neu la phep '-'
    andi  $a3, $t2, 0xFFFF
    addiu $t4, $zero, 45
    bne   $a0, $t4, try_O1_encode
    subu  $a3, $zero, $a3            # $a3 = -n

try_O1_encode:
    # 6) Ma hoa lenh moi: addi TR(d-2), TR(d-2), +-n
    addiu $a0, $zero, 8              # op = 8 (addi)
    addiu $a1, $t0, 6                # rs = TR(d - 2) = d + 6
    addu  $a2, $a1, $zero            # rt = TR(d - 2) = d + 6
    jal   enc_i

    # 7) Ghi de thang vao write_ptr - 4 (khong doi write_ptr)
    lw    $t1, write_ptr
    sw    $v0, -4($t1)

    addiu $v0, $zero, 1              # tra ve 1: da toi uu
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra

try_O1_fail:
    addu  $v0, $zero, $zero          # tra ve 0: khong toi uu
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra