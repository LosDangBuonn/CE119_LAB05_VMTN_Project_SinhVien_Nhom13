# ==============================================================================
# TV3 - compile va bao loi (E1, E2, E3)
# Quy uoc chung ca nhom:
#   $s0 = vi tri doc chuoi, $s1 = vi tri ghi ma, $s2 = d (so thanh ghi tam)
# Can cac thu tuc cua TV1 (gen_end) va TV2 (peek, expr) khi ghep file.
# Can trong .data:  err_sp: .word 0   va   str_start: .word 0
# ==============================================================================

# ------------------------------------------------------------------------------
# compile: bien dich mot cau gan "bien = bieu thuc" thanh ma may trong vung code
# Tham so:  $a0 = dia chi chuoi nguon
# Ket qua:  thanh cong: $v0 = 0, $v1 = chi so bien duoc gan (0..7)
#           co loi:     $v0 = ma loi (1, 2, 3), $v1 = cot loi (dem tu 1)
#           khong in gi ra man hinh
# Thay doi: $a0..$a3, $v0, $v1, $t0..$t5, $s0..$s2
# ------------------------------------------------------------------------------
compile:
    addi $sp, $sp, -8           # khung 8 byte: 0($sp) = $ra, 4($sp) = k
    sw   $ra, 0($sp)
    sw   $sp, err_sp            # nho $sp cua compile de quay ve khi co loi

    sw   $a0, str_start         # nho dau chuoi de tinh cot loi
    move $s0, $a0               # bat dau doc tu dau chuoi
    la   $s1, code              # bat dau ghi o dau vung code
    li   $s2, 0                 # d = 0

    # 1. Ten bien ve trai phai la 'a'..'h'
    jal  peek
    li   $t0, 'a'
    blt  $v0, $t0, compile_e1
    li   $t0, 'h'
    bgt  $v0, $t0, compile_e1
    addi $t0, $v0, -97          # k = ky tu - 'a'
    sw   $t0, 4($sp)
    addi $s0, $s0, 1

    # 2. Tiep theo phai la '='
    jal  peek
    li   $t0, '='
    bne  $v0, $t0, compile_e1
    addi $s0, $s0, 1

    # 3. Phan tich ve phai
    jal  expr

    # 4. Sau bieu thuc chi duoc la het dong
    jal  peek
    beq  $v0, $zero, compile_ok
    li   $t0, 10                # '\n'
    beq  $v0, $t0, compile_ok
    li   $t0, 13                # '\r'
    beq  $v0, $t0, compile_ok
    j    compile_e1             # con ky tu thua -> E1

compile_ok:
    lw   $a0, 4($sp)
    jal  gen_end                # sinh sw, add $v0, jr $ra
    li   $v0, 0
    lw   $v1, 4($sp)
    j    compile_done

compile_e1:
    li   $a0, 1
    move $a1, $s0
    j    raise_error

compile_err:
    lw   $sp, err_sp            # bo het cac khung de quy dang do
compile_done:
    lw   $ra, 0($sp)
    addi $sp, $sp, 8
    jr   $ra

# ------------------------------------------------------------------------------
# raise_error: dat ma loi, tinh cot loi roi nhay ve compile_err
# Tham so:  $a0 = ma loi (1, 2, 3), $a1 = dia chi ky tu gay loi
# Ket qua:  $v0 = ma loi, $v1 = cot loi (dem tu 1); khong quay lai noi goi
# Thay doi: $v0, $v1, $t0
# ------------------------------------------------------------------------------
raise_error:
    move $v0, $a0
    lw   $t0, str_start
    sub  $v1, $a1, $t0          # cot = (dia chi loi - dau chuoi) + 1
    addi $v1, $v1, 1
    j    compile_err
