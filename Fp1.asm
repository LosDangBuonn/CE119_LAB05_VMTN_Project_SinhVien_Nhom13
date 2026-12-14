.data
    
.text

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
    addiu $sp, $sp, -4
    sw    $ra, 0($sp)

    addiu $t0, $zero, 43
    beq   $a0, $t0, gen_op_add
    addiu $t0, $zero, 45
    beq   $a0, $t0, gen_op_sub
    addiu $a3, $zero, 0x2A
    j     gen_op_build

gen_op_add:
    addiu $a3, $zero, 0x20
    j     gen_op_build

gen_op_sub:
    addiu $a3, $zero, 0x22

gen_op_build:
    la    $t0, depth
    lw    $t1, 0($t0)
    addiu $t2, $zero, 17
    subu  $a0, $t2, $t1
    addiu $t2, $zero, 16
    subu  $a1, $t2, $t1
    addu  $a2, $a0, $zero

    jal   enc_r
    addu  $a0, $v0, $zero
    jal   emit

    la    $t0, depth
    lw    $t1, 0($t0)
    addiu $t1, $t1, -1
    sw    $t1, 0($t0)

    addu  $v0, $zero, $zero
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra	
