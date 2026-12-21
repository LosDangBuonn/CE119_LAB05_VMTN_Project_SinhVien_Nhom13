.text
# gen_var: sinh lenh lw nap bien vao TR(d).
# Vao: $a0 = chi so bien k (0..7).
# Ra: $v0 = 0 neu thanh cong, 3 neu het thanh ghi.
# Doi: $a0..$a3, $v0, $t0, $t1, $t4..$t7.
gen_var:
    sll   $a3, $a0, 2
    li    $a0, 35
    li    $a1, 4
    j     load_i    # phan chung trong gen_const.asm
