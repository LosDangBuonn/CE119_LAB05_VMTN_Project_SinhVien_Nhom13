.data
.align 2
vars:       .word 13, 25, 3, 97, 0, 0, 0, 0    # a=13, b=25, c=3, d=97, e..h=0
code:       .space 512                         # vung chua ma may (toi da 128 lenh)
write_ptr:  .word 0                            # con tro ghi lenh tiep theo
depth:      .word 0                            # so thanh ghi tam dang dung (d)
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
