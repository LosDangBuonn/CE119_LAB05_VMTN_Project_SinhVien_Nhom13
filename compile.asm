# ==============================================================================
# File: src/compile.asm (TV3)
# Thu tuc: gen_end, set_error, compile
# ==============================================================================
.text

# ------------------------------------------------------------------------------
# gen_end
# Muc dich : Sinh 3 lenh cuoi: sw TR(0), 4k($a0); add $v0, TR(0), $zero; jr $ra
# Dau vao  : $a0 = k (chi so bien dich 0..7)
# Dau ra   : $v0 = 0
# Thay doi : $t0, $a0..$a3, $v0 (khong doi depth; TR(0) = 15 = $t7 voi m = 3)
# Frame    : 8 byte (4($sp) = $ra, 0($sp) = k)
# ------------------------------------------------------------------------------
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

# ------------------------------------------------------------------------------
# set_error
# Muc dich : Ghi nhan loi dau tien va tinh cot (dem tu 1)
# Dau vao  : $a0 = ma loi (1..3), $a1 = dia chi ky tu gay loi
# Dau ra   : $v0 = ma loi da luu
# Thay doi : $t0, $t1, $v0
# Frame    : 0 byte (thu tuc la)
# ------------------------------------------------------------------------------
set_error:
    lw      $t0, err_code
    bne     $t0, $zero, set_error_done    # da co loi truoc do -> giu nguyen

    sw      $a0, err_code
    lw      $t1, src_start
    subu    $t1, $a1, $t1                 # offset tinh tu 0
    addi    $t1, $t1, 1                   # cot tinh tu 1
    sw      $t1, err_col
    move    $t0, $a0

set_error_done:
    move    $v0, $t0
    jr      $ra

# ------------------------------------------------------------------------------
# compile
# Muc dich : Khoi tao trang thai, kiem tra bien dich, '=', goi expr va gen_end
# Dau vao  : $a0 = dia chi chuoi nguon
# Dau ra   : Thanh cong: $v0 = 0, $v1 = k | Loi: $v0 = 1..3 (khong in, khong chay)
# Thay doi : $t0, $t1, $a0..$a3, $v0, $v1, src_start, cursor, write_ptr, depth, err_*
# Frame    : 8 byte (4($sp) = $ra, 0($sp) = k)
# ------------------------------------------------------------------------------
compile:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)

    # Reset trang thai cho cau moi (khong dung vao O1 va vars)
    sw      $a0, src_start
    sw      $a0, cursor
    la      $t0, code
    sw      $t0, write_ptr
    sw      $zero, depth
    sw      $zero, err_code
    sw      $zero, err_col

    # 1) Kiem tra bien dich 'a'..'h' (ASCII 97..104)
    jal     peek
    li      $t0, 97
    blt     $v0, $t0, compile_e1
    li      $t0, 104
    bgt     $v0, $t0, compile_e1

    addi    $t0, $v0, -97                 # k = char - 'a'
    sw      $t0, 0($sp)
    lw      $t1, cursor
    addi    $t1, $t1, 1
    sw      $t1, cursor

    # 2) Kiem tra dau '=' (ASCII 61)
    jal     peek
    li      $t0, 61
    bne     $v0, $t0, compile_e1
    lw      $t1, cursor
    addi    $t1, $t1, 1
    sw      $t1, cursor

    # 3) Phan tich va sinh ma bieu thuc (TV2)
    jal     expr
    beq     $v0, $zero, compile_after_expr
    move    $a0, $v0                 # expr tra loi: neu TV2 chua ghi thi ghi o day
    lw      $a1, cursor
    jal     set_error                # khong lam gi neu da co loi truoc do
    j       compile_fail

compile_after_expr: 
    # 4) Kiem tra ky tu thua sau bieu thuc (chi chap nhan NUL=0, LF=10, CR=13)
    jal     peek
    beq     $v0, $zero, compile_check_depth
    li      $t0, 10
    beq     $v0, $t0, compile_check_depth
    li      $t0, 13
    beq     $v0, $t0, compile_check_depth
    j       compile_e1

compile_check_depth:
    lw      $t0, depth
    li      $t1, 1
    bne     $t0, $t1, compile_e1

    # 5) Sinh 3 lenh ket thuc va tra thanh cong
    lw      $a0, 0($sp)
    jal     gen_end
    li      $v0, 0
    lw      $v1, 0($sp)
    j       compile_done

compile_e1:
    li      $a0, 1
    lw      $a1, cursor
    jal     set_error

compile_fail:
    lw      $v0, err_code

compile_done:
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
