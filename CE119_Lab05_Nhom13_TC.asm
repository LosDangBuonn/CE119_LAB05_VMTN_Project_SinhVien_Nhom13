# CE119 LAB 05 - Nhom 13 - m = 0: OP '&' (and, 0x24), TR(d) = 8 + d ($t0..$t7). a = 10, b = 25, c = 3, d = 100.
# MARS: bat Self-modifying code, tat Delayed branching, bat Initialize Program Counter to global main.
# Bien dung chung nam trong bo nho (cursor, write_ptr, depth, O1). Loi bao qua set_error. Loi chinh khong dung $s.
.data
.align 2
vars:       .word 10, 25, 3, 100, 0, 0, 0, 0   # a..h, bien thu k o offset 4k
vars_init:  .word 10, 25, 3, 100, 0, 0, 0, 0   # gia tri ban dau, dung cho che do #
code:       .space 512                         # vung ma may, toi da 128 lenh
write_ptr:  .word 0                            # con tro ghi lenh tiep theo
depth:      .word 0                            # d = so thanh ghi tam dang dung
cursor:     .word 0                            # con tro doc chuoi nguon
str_start:  .word 0                            # dau chuoi nguon (tinh cot loi)
err_sp:     .word 0                            # $sp cua compile de thoat khi loi
O1:         .word 0                         # co toi uu O1 (0 tat, 1 bat)
line_buf:   .space 84                          # 80 ky tu + LF + NUL
str_prompt: .asciiz "> "
str_eq:     .asciiz " = "
str_o1_0:   .asciiz "O1 = 0\n"
str_o1_1:   .asciiz "O1 = 1\n"
str_err1:   .asciiz "Loi E"
str_err2:   .asciiz " tai cot "
demo1:      .asciiz "e = a + 5"
demo2:      .asciiz "e = a + (b - 3)"
demo3:      .asciiz "f = d - b - c"
demo4:      .asciiz "g = a + b & d - 70"
demo5:      .asciiz "h = (a & b) + (c & d) - 1"
demo6:      .asciiz "e = e + 1"
.align 2
demo_list:  .word demo1, demo2, demo3, demo4, demo5, demo6

# bang ten 32 thanh ghi MIPS chuan va chuoi dung de in hop ngu (TC2)
tc_r0: .asciiz "$zero"
tc_r1: .asciiz "$at"
tc_r2: .asciiz "$v0"
tc_r3: .asciiz "$v1"
tc_r4: .asciiz "$a0"
tc_r5: .asciiz "$a1"
tc_r6: .asciiz "$a2"
tc_r7: .asciiz "$a3"
tc_r8: .asciiz "$t0"
tc_r9: .asciiz "$t1"
tc_r10: .asciiz "$t2"
tc_r11: .asciiz "$t3"
tc_r12: .asciiz "$t4"
tc_r13: .asciiz "$t5"
tc_r14: .asciiz "$t6"
tc_r15: .asciiz "$t7"
tc_r16: .asciiz "$s0"
tc_r17: .asciiz "$s1"
tc_r18: .asciiz "$s2"
tc_r19: .asciiz "$s3"
tc_r20: .asciiz "$s4"
tc_r21: .asciiz "$s5"
tc_r22: .asciiz "$s6"
tc_r23: .asciiz "$s7"
tc_r24: .asciiz "$t8"
tc_r25: .asciiz "$t9"
tc_r26: .asciiz "$k0"
tc_r27: .asciiz "$k1"
tc_r28: .asciiz "$gp"
tc_r29: .asciiz "$sp"
tc_r30: .asciiz "$fp"
tc_r31: .asciiz "$ra"
.align 2
tc_reg_names: .word tc_r0, tc_r1, tc_r2, tc_r3, tc_r4, tc_r5, tc_r6, tc_r7
              .word tc_r8, tc_r9, tc_r10, tc_r11, tc_r12, tc_r13, tc_r14, tc_r15
              .word tc_r16, tc_r17, tc_r18, tc_r19, tc_r20, tc_r21, tc_r22, tc_r23
              .word tc_r24, tc_r25, tc_r26, tc_r27, tc_r28, tc_r29, tc_r30, tc_r31

tc_str_gap:     .asciiz "   "
tc_str_comma:   .asciiz ", "
tc_str_lparen:  .asciiz "("
tc_str_rparen:  .asciiz ")"
tc_str_addi:    .asciiz "addi "
tc_str_lw:      .asciiz "lw "
tc_str_sw:      .asciiz "sw "
tc_str_add:     .asciiz "add "
tc_str_sub:     .asciiz "sub "
tc_str_and:     .asciiz "and "
tc_str_or:      .asciiz "or "
tc_str_xor:     .asciiz "xor "
tc_str_slt:     .asciiz "slt "
tc_str_jr:      .asciiz "jr "
tc_str_unknown: .asciiz "??? "


.text
.globl main
# main: in "> ", doc dong, ! doi O1, # chay 6 cau demo, dong trong thoat (syscall 10). Doi $a0, $a1, $t0..$t3, $s3, $s4, $v0.
main:
main_loop:
    la   $a0, str_prompt
    li   $v0, 4
    syscall
    la   $a0, line_buf
    li   $a1, 82
    li   $v0, 8
    syscall
    lbu  $t1, line_buf
    beq  $t1, $zero, main_exit
    li   $t2, 10
    beq  $t1, $t2, main_exit        # dong trong -> thoat
    li   $t2, '!'
    beq  $t1, $t2, main_toggle_o1
    li   $t2, '#'
    beq  $t1, $t2, main_run_demo
    la   $a0, line_buf
    jal  process_stmt
    j    main_loop
main_toggle_o1:
    lw   $t0, O1
    xori $t0, $t0, 1
    sw   $t0, O1
    la   $a0, str_o1_0
    beq  $t0, $zero, main_print_o1
    la   $a0, str_o1_1
main_print_o1:
    li   $v0, 4
    syscall
    j    main_loop
main_run_demo:
    la   $t0, vars_init             # tra cac bien ve gia tri ban dau
    la   $t1, vars
    li   $t2, 8
main_reset:
    lw   $t3, 0($t0)
    sw   $t3, 0($t1)
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, -1
    bne  $t2, $zero, main_reset
    la   $s3, demo_list             # $s3 = con tro danh sach, $s4 = so cau con lai
    li   $s4, 6
main_demo_loop:
    lw   $a0, 0($s3)
    li   $v0, 4
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
    lw   $a0, 0($s3)
    jal  process_stmt
    addi $s3, $s3, 4
    addi $s4, $s4, -1
    bne  $s4, $zero, main_demo_loop
    j    main_loop
main_exit:
    li   $v0, 10
    syscall

# process_stmt: $a0 = dia chi chuoi. Dung: in ma may, chay ma, in "x = gia tri". Sai: chi in "Loi E<ma> tai cot <cot>", khong ghi vars. Doi $a*, $t*, $v*. Frame 8: 0($sp) = $ra, 4($sp) = k.
process_stmt:
    addi $sp, $sp, -8
    sw   $ra, 0($sp)
    jal  compile
    bne  $v0, $zero, ps_err
    sw   $v1, 4($sp)
    la   $a0, code
    lw   $a1, write_ptr             # dia chi sau lenh cuoi THAT
    jal  tc_walk
    jal  run_code
    move $t0, $v0
    lw   $a0, 4($sp)
    addi $a0, $a0, 97
    li   $v0, 11
    syscall
    la   $a0, str_eq
    li   $v0, 4
    syscall
    move $a0, $t0
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
    j    ps_done
ps_err:
    move $t0, $v0
    move $t1, $v1
    la   $a0, str_err1
    li   $v0, 4
    syscall
    move $a0, $t0
    li   $v0, 1
    syscall
    la   $a0, str_err2
    li   $v0, 4
    syscall
    move $a0, $t1
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
ps_done:
    lw   $ra, 0($sp)
    addi $sp, $sp, 8
    jr   $ra

# enc_r: ma hoa lenh R, op va shamt bang 0. $a0 = rs, $a1 = rt, $a2 = rd, $a3 = funct, tra $v0 = word. Doi $v0, $t4..$t7.
enc_r:
	andi $t7, $a0, 0x1F
	sll $t7, $t7, 21
	andi $t6, $a1, 0x1F
	sll $t6, $t6, 16
	andi $t5, $a2, 0x1F
	sll $t5, $t5, 11
	andi $t4, $a3, 0x3F
	or $v0, $t4, $t5
	or $v0, $v0, $t7
	or $v0, $v0, $t6
	jr $ra
# enc_i: ma hoa lenh I, giu 16 bit thap cua imm. $a0 = op, $a1 = rs, $a2 = rt, $a3 = imm, tra $v0 = word. Doi $v0, $t4..$t7.
enc_i:
	andi $t7, $a0, 0x3F
	sll $t7, $t7, 26
	andi $t6, $a1, 0x1F
	sll $t6, $t6, 21
	andi $t5, $a2, 0x1F
	sll $t5, $t5, 16
	andi $t4, $a3, 0xFFFF
	or $v0, $t4, $t5
	or $v0, $v0, $t7
	or $v0, $v0, $t6
	jr $ra
# emit: $a0 = word, ghi tai write_ptr roi tang write_ptr them 4. Khong doi depth. Doi $t0, $t1.
emit:
	la $t0, write_ptr
	lw $t1, 0($t0)
	sw $a0, 0($t1)
	addiu $t1, $t1, 4
	sw $t1, 0($t0)
	jr $ra
# gen_op: $a0 = ky tu + - &, gop hai toan hang vao TR(d-2) (thu O1 truoc), depth giam 1, tra $v0 = 0. Doi $a0..$a3, $t0, $t1, $v0. Frame 8: 4($sp) = $ra, 0($sp) = toan tu.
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
    addiu $a3, $zero, 0x24           # '&' -> and
    j     gen_op_build
gen_op_add:
    addiu $a3, $zero, 0x20
    j     gen_op_build
gen_op_sub:
    addiu $a3, $zero, 0x22
gen_op_build:
    la    $t0, depth
    lw    $t1, 0($t0)
    addiu $a0, $t1, 6                # rs = TR(d-2) = d + 6
    addiu $a1, $t1, 7                # rt = TR(d-1) = d + 7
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
# try_O1: $a0 = ky tu + hoac -, neu dung dieu kien thi ghi de lenh cuoi bang addi TR(d-2), TR(d-2), +-n. Tra $v0 = 1 neu da ghi de, 0 neu giu nguyen. Khong doi depth va write_ptr. Doi $a0..$a3, $t0..$t7, $v0. Frame 4: 0($sp) = $ra.
try_O1:
    addiu $sp, $sp, -4
    sw    $ra, 0($sp)
    lw    $t0, O1
    beq   $t0, $zero, try_O1_fail
    addiu $t0, $zero, 43
    beq   $a0, $t0, try_O1_op_ok
    addiu $t0, $zero, 45
    bne   $a0, $t0, try_O1_fail
try_O1_op_ok:
    lw    $t1, write_ptr
    la    $t0, code
    sltu  $t2, $t0, $t1
    beq   $t2, $zero, try_O1_fail
    lw    $t2, -4($t1)
    srl   $t3, $t2, 26
    addiu $t0, $zero, 8
    bne   $t3, $t0, try_O1_fail      # op phai la 8 (addi)
    srl   $t3, $t2, 21
    andi  $t3, $t3, 0x1F
    bne   $t3, $zero, try_O1_fail    # rs phai la $zero
    srl   $t3, $t2, 16
    andi  $t3, $t3, 0x1F
    lw    $t0, depth
    addiu $t4, $t0, 7                # TR(d-1)
    bne   $t3, $t4, try_O1_fail
    andi  $a3, $t2, 0xFFFF
    addiu $t4, $zero, 45
    bne   $a0, $t4, try_O1_encode
    subu  $a3, $zero, $a3            # phep tru: -n
try_O1_encode:
    addiu $a0, $zero, 8
    addiu $a1, $t0, 6                # rs = TR(d-2)
    addu  $a2, $a1, $zero            # rt = TR(d-2)
    jal   enc_i
    lw    $t1, write_ptr
    sw    $v0, -4($t1)               # ghi de, khong doi write_ptr
    addiu $v0, $zero, 1
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra
try_O1_fail:
    addu  $v0, $zero, $zero
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra

# gen_const: sinh addi TR(d), $zero, n qua load_i.
# Vao: $a0 = n (0..32767), d = depth, write_ptr.
# Ra: $v0 = 0, tang depth va ghi 1 lenh. Het thanh ghi: $v0 = 3, khong ghi.
# Doi: $a0..$a3, $v0, $t0, $t1, $t4..$t7.
gen_const:
    move  $a3, $a0
    li    $a0, 8
    move  $a1, $zero
# load_i: ma hoa va ghi lenh I cho gen_const va gen_var.
# Vao: $a0 = opcode, $a1 = rs, $a3 = immediate, depth, write_ptr.
# Ra: $v0 = 0, depth tang 1, write_ptr tang 4. Neu depth >= 8 thi tra 3, khong ghi.
# Doi: $a0, $a2, $v0, $t0, $t1, $t4..$t7.
# Stack khi con thanh ghi: 4($sp) luu $ra, 0($sp) luu depth cu.
load_i:
    lw    $t0, depth
    sltiu $t1, $t0, 8
    beq   $t1, $zero, load_full
    addiu $a2, $t0, 8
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
# gen_var: sinh lw TR(d), 4k($a0) qua load_i.
# Vao: $a0 = chi so bien k (0..7), d = depth, write_ptr.
# Ra: $v0 = 0, tang depth va ghi 1 lenh. Het thanh ghi: $v0 = 3, khong ghi.
# Doi: $a0..$a3, $v0, $t0, $t1, $t4..$t7.
gen_var:
    sll   $a3, $a0, 2
    li    $a0, 35
    li    $a1, 4
    j     load_i
# peek: bo qua cac dau cach ASCII 32.
# Vao: cursor tro den vi tri dang doc.
# Ra: $v0 = ma ky tu sau cac dau cach, cursor van tro vao ky tu do.
# Doi: $t0, $t1, $v0.
peek:
    lw    $t0, cursor
    li    $t1, 32
peek_loop:
    lbu   $v0, 0($t0)
    bne   $v0, $t1, peek_done
    addiu $t0, $t0, 1
    j     peek_loop
peek_done:
    sw    $t0, cursor
    jr    $ra
# read_number: doc day chu so thap phan.
# Vao: cursor tro vao chu so dau tien.
# Ra: $v0 = 0, $v1 = n, cursor tro sau day so. Neu n > 32767 thi bao E2 tai chu so dau.
# Doi: $t0..$t3, $v0, $v1. Khi loi dung them $a0, $a1 va nhay den set_error.
read_number:
    lw    $t0, cursor
    move  $v1, $zero
num_loop:
    lbu   $t1, 0($t0)
    addiu $t1, $t1, -48
    sltiu $t2, $t1, 10
    beq   $t2, $zero, num_done
    sll   $t2, $v1, 3
    sll   $t3, $v1, 1
    addu  $v1, $t2, $t3
    addu  $v1, $v1, $t1
    srl   $t2, $v1, 15
    bne   $t2, $zero, num_error
    addiu $t0, $t0, 1
    j     num_loop
num_done:
    sw    $t0, cursor
    move  $v0, $zero
    jr    $ra
num_error:
    li    $a0, 2
    lw    $a1, cursor            # van o chu so dau
    j     set_error
# factor: doc bien, hang so hoac (expr).
# Vao: cursor, depth, write_ptr. Bieu thuc trong ngoac dung co O1.
# Ra: $v0 = 0, them 1 toan hang, cap nhat cursor va write_ptr. Loi E1/E2/E3 qua set_error.
# Doi ke ca ham con: $a0..$a3, $v0, $v1, $t0..$t7.
# Stack 8 byte: 4($sp) luu $ra.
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
# sum: xu ly cac factor noi bang + hoac - tu trai sang phai.
# Vao: cursor, depth, write_ptr, O1.
# Ra: $v0 = 0, them 1 ket qua, cap nhat cursor va write_ptr. Loi qua set_error.
# Doi ke ca ham con: $a0..$a3, $v0, $v1, $t0..$t7.
# Stack 8 byte: 4($sp) luu $ra, 0($sp) luu dau + hoac - khi goi factor.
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
# expr: xu ly cac sum noi bang & tu trai sang phai.
# Vao: cursor, depth, write_ptr, O1.
# Ra: $v0 = 0, them 1 ket qua, cap nhat cursor va write_ptr. Loi qua set_error.
# Doi ke ca ham con: $a0..$a3, $v0, $v1, $t0..$t7.
# Stack 8 byte: 4($sp) luu $ra.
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

# gen_end: $a0 = k cua bien dich, sinh sw TR(0), 4k($a0), add $v0, TR(0), $zero, jr $ra (TR(0) = $t0 vi m = 0). Khong doi depth. Tra $v0 = 0. Doi $a0..$a3, $t0, $v0. Frame 8: 4($sp) = $ra, 0($sp) = k.
gen_end:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $a0, 0($sp)
    li      $a0, 43
    li      $a1, 4
    li      $a2, 8
    lw      $t0, 0($sp)
    sll     $a3, $t0, 2
    jal     enc_i
    move    $a0, $v0
    jal     emit
    li      $a0, 8
    li      $a1, 0
    li      $a2, 2
    li      $a3, 0x20
    jal     enc_r
    move    $a0, $v0
    jal     emit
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
# compile: $a0 = dia chi chuoi nguon, dat lai cursor, write_ptr, depth. Dung: $v0 = 0, $v1 = k. Sai: $v0 = 1..3, $v1 = cot loi (tu 1). Khong in, khong chay ma. Doi $a*, $t*, $v*. Frame 8: 0($sp) = $ra, 4($sp) = k, err_sp = $sp cua frame nay.
compile:
    addi $sp, $sp, -8
    sw   $ra, 0($sp)
    sw   $sp, err_sp
    sw   $a0, str_start
    sw   $a0, cursor
    la   $t0, code
    sw   $t0, write_ptr
    sw   $zero, depth
    jal  peek                   # ten bien a..h
    li   $t0, 'a'
    blt  $v0, $t0, compile_e1
    li   $t0, 'h'
    bgt  $v0, $t0, compile_e1
    addi $t0, $v0, -97
    sw   $t0, 4($sp)
    lw   $t1, cursor
    addi $t1, $t1, 1
    sw   $t1, cursor
    jal  peek                   # dau =
    li   $t0, '='
    bne  $v0, $t0, compile_e1
    lw   $t1, cursor
    addi $t1, $t1, 1
    sw   $t1, cursor
    jal  expr
    bne  $v0, $zero, compile_ecode
    jal  peek                   # sau expr chi duoc het dong
    beq  $v0, $zero, compile_ok
    li   $t0, 10
    beq  $v0, $t0, compile_ok
    li   $t0, 13
    beq  $v0, $t0, compile_ok
compile_e1:
    li   $a0, 1
    lw   $a1, cursor
    j    set_error
compile_ecode:
    move $a0, $v0
    lw   $a1, cursor
    j    set_error
compile_ok:
    lw   $a0, 4($sp)
    jal  gen_end
    li   $v0, 0
    lw   $v1, 4($sp)
    j    compile_done
compile_err:
    lw   $sp, err_sp            # bo cac khung de quy dang do
compile_done:
    lw   $ra, 0($sp)
    addi $sp, $sp, 8
    jr   $ra
# set_error: $a0 = ma loi, $a1 = dia chi ky tu sai. Khong quay lai noi goi: dat $v0 = ma, $v1 = cot roi nhay ve compile_err de thu hoi khung. Doi $v0, $v1, $t0.
set_error:
    move $v0, $a0
    lw   $t0, str_start
    sub  $v1, $a1, $t0
    addi $v1, $v1, 1
    j    compile_err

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

# tc_walk: $a0 = &code, $a1 = dia chi sau lenh cuoi (write_ptr), moi lenh in 1 dong hex roi hop ngu. Doi $a0, $v0, $t0..$t8. Frame 12: 8($sp) = $ra, 4($sp) = $s0, 0($sp) = $s1.
tc_walk:
    addiu $sp, $sp, -12
    sw    $ra, 8($sp)
    sw    $s0, 4($sp)
    sw    $s1, 0($sp)
    move  $s0, $a0
    move  $s1, $a1
tc_walk_loop:
    beq   $s0, $s1, tc_walk_done
    lw    $t0, 0($s0)
    move  $a0, $t0
    li    $v0, 34
    syscall
    la    $a0, tc_str_gap
    li    $v0, 4
    syscall
    lw    $a0, 0($s0)
    jal   print_asm
    li    $a0, 10
    li    $v0, 11
    syscall
    addiu $s0, $s0, 4
    j     tc_walk_loop
tc_walk_done:
    lw    $s1, 0($sp)
    lw    $s0, 4($sp)
    lw    $ra, 8($sp)
    addiu $sp, $sp, 12
    jr    $ra

# print_asm: $a0 = ma may, giai ma R (add sub and or xor slt jr) va I (addi lw sw), in hop ngu khong xuong dong, opcode la thi in ???. Doi $a0, $v0, $t0..$t8. Frame 4: 0($sp) = $ra.
print_asm:
    addiu $sp, $sp, -4
    sw    $ra, 0($sp)
    move  $t8, $a0
    srl   $t0, $t8, 26
    bne   $t0, $zero, pa_itype
    j     pa_rtype

pa_itype:
    srl   $t1, $t8, 21
    andi  $t1, $t1, 0x1F      # rs
    srl   $t2, $t8, 16
    andi  $t2, $t2, 0x1F      # rt
    andi  $t3, $t8, 0xFFFF
    sll   $t3, $t3, 16        # mo rong dau: day trai 16
    sra   $t3, $t3, 16        # roi dich phai so hoc 16
    li    $t4, 8
    beq   $t0, $t4, pa_addi
    li    $t4, 35
    beq   $t0, $t4, pa_lw
    li    $t4, 43
    beq   $t0, $t4, pa_sw
    j     pa_unknown

pa_addi:
    la    $a0, tc_str_addi
    li    $v0, 4
    syscall
    move  $a0, $t2
    jal   print_reg
    la    $a0, tc_str_comma
    li    $v0, 4
    syscall
    move  $a0, $t1
    jal   print_reg
    la    $a0, tc_str_comma
    li    $v0, 4
    syscall
    move  $a0, $t3
    li    $v0, 1
    syscall
    j     pa_done

pa_lw:
    la    $a0, tc_str_lw
    j     pa_mem
pa_sw:
    la    $a0, tc_str_sw
pa_mem:
    li    $v0, 4
    syscall
    move  $a0, $t2
    jal   print_reg
    la    $a0, tc_str_comma
    li    $v0, 4
    syscall
    move  $a0, $t3
    li    $v0, 1
    syscall
    la    $a0, tc_str_lparen
    li    $v0, 4
    syscall
    move  $a0, $t1
    jal   print_reg
    la    $a0, tc_str_rparen
    li    $v0, 4
    syscall
    j     pa_done

pa_rtype:
    srl   $t1, $t8, 21
    andi  $t1, $t1, 0x1F      # rs
    srl   $t2, $t8, 16
    andi  $t2, $t2, 0x1F      # rt
    srl   $t5, $t8, 11
    andi  $t5, $t5, 0x1F      # rd
    andi  $t6, $t8, 0x3F      # funct
    li    $t4, 0x20
    beq   $t6, $t4, pa_add
    li    $t4, 0x22
    beq   $t6, $t4, pa_sub
    li    $t4, 0x24
    beq   $t6, $t4, pa_and
    li    $t4, 0x25
    beq   $t6, $t4, pa_or
    li    $t4, 0x26
    beq   $t6, $t4, pa_xor
    li    $t4, 0x2A
    beq   $t6, $t4, pa_slt
    li    $t4, 0x08
    beq   $t6, $t4, pa_jr
    j     pa_unknown

pa_add:
    la    $a0, tc_str_add
    j     pa_r3
pa_sub:
    la    $a0, tc_str_sub
    j     pa_r3
pa_and:
    la    $a0, tc_str_and
    j     pa_r3
pa_or:
    la    $a0, tc_str_or
    j     pa_r3
pa_xor:
    la    $a0, tc_str_xor
    j     pa_r3
pa_slt:
    la    $a0, tc_str_slt
pa_r3:
    li    $v0, 4
    syscall
    move  $a0, $t5
    jal   print_reg
    la    $a0, tc_str_comma
    li    $v0, 4
    syscall
    move  $a0, $t1
    jal   print_reg
    la    $a0, tc_str_comma
    li    $v0, 4
    syscall
    move  $a0, $t2
    jal   print_reg
    j     pa_done

pa_jr:
    la    $a0, tc_str_jr
    li    $v0, 4
    syscall
    move  $a0, $t1
    jal   print_reg
    j     pa_done

pa_unknown:
    la    $a0, tc_str_unknown
    li    $v0, 4
    syscall

pa_done:
    lw    $ra, 0($sp)
    addiu $sp, $sp, 4
    jr    $ra

# print_reg: $a0 = so hieu thanh ghi 0..31, in ten chuan ($zero ... $ra) khong xuong dong. Chi doi $a0, $v0.
print_reg:
    la    $v0, tc_reg_names
    sll   $a0, $a0, 2
    addu  $v0, $v0, $a0
    lw    $a0, 0($v0)
    li    $v0, 4
    syscall
    jr    $ra
