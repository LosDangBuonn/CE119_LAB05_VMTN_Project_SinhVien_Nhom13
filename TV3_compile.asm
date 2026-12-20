# ==============================================================================
# File: TV3_compile.asm (m = 0)
# Phu trach: compile va set_error (khop giao dien cursor, write_ptr, depth cua TV1 & TV2)
# ==============================================================================
.text

# ------------------------------------------------------------------------------
# compile: bien dich chuoi nguon "bien = bieu thuc" thanh ma may trong vung code
# Tham so:  $a0 = dia chi chuoi nguon (ket thuc bang 0 hoac '\n')
# Ket qua:  Thanh cong: $v0 = 0, $v1 = chi so bien duoc gan (0..7)
#           Co loi:     $v0 = ma loi (1, 2, 3), $v1 = cot bao loi (dem tu 1)
#           Khong in ra man hinh.
# Thay doi: $a0..$a3, $v0, $v1, $t0..$t7
# ------------------------------------------------------------------------------
compile:
    addiu $sp, $sp, -8          # 4($sp) = $ra, 0($sp) = k (chi so bien ve trai)
    sw    $ra, 4($sp)

    # Khoi tao cac bien toan cuc truoc khi dich
    sw    $a0, str_start        # luu dau chuoi de tinh cot khi bao loi
    sw    $a0, cursor           # dat vi tri doc o dau chuoi
    la    $t0, code
    sw    $t0, write_ptr        # dat vi tri ghi o dau vung code
    sw    $zero, depth          # depth (d) = 0

    # 1. Doc ten bien ve trai ('a'..'h')
    jal   peek
    addiu $t0, $v0, -97         # k = ky tu - 'a'
    sltiu $t1, $t0, 8           # kiem tra 0 <= k < 8
    beq   $t1, $zero, compile_e1
    sw    $t0, 0($sp)           # giu k tren khung ngan xep

    lw    $t0, cursor
    addiu $t0, $t0, 1           # doc qua ten bien
    sw    $t0, cursor

    # 2. Kiem tra va doc qua dau '=' (ASCII 61)
    jal   peek
    li    $t0, 61
    bne   $v0, $t0, compile_e1

    lw    $t0, cursor
    addiu $t0, $t0, 1           # doc qua '='
    sw    $t0, cursor

    # 3. Phan tich ve phai (expr)
    jal   expr
    bne   $v0, $zero, compile_fail

    # 4. Kiem tra khong con ky tu thua sau bieu thuc
    jal   peek
    beq   $v0, $zero, compile_finish
    li    $t0, 10               # '\n'
    beq   $v0, $t0, compile_finish
    li    $t0, 13               # '\r'
    beq   $v0, $t0, compile_finish
    j     compile_e1

compile_finish:
    lw    $a0, 0($sp)           # k
    jal   gen_end               # sinh 3 lenh cuoi: sw, add $v0, jr $ra
    move  $v0, $zero            # $v0 = 0 (thanh cong)
    lw    $v1, 0($sp)           # $v1 = k (chi so bien duoc gan)
    j     compile_done

compile_e1:
    li    $a0, 1
    lw    $a1, cursor
    jal   set_error

compile_fail:
    lw    $v1, err_col          # $v0 da chua ma loi 1..3, $v1 = cot loi

compile_done:
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra

# ------------------------------------------------------------------------------
# set_error: ghi nhan cot bao loi va tra ma loi ve $v0 (TV2 goi khi gap loi)
# Tham so:  $a0 = ma loi (1, 2 hoac 3), $a1 = dia chi ky tu gay loi
# Ket qua:  luu cot loi (dem tu 1) vao err_col, tra $v0 = ma loi
# Thay doi: $v0, $t0
# ------------------------------------------------------------------------------
set_error:
    move  $v0, $a0
    lw    $t0, str_start
    subu  $t0, $a1, $t0
    addiu $t0, $t0, 1           # cot dem tu 1
    sw    $t0, err_col
    jr    $ra
