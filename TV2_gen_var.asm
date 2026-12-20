.text
# gen_var: $a0=k (0..7), $v0=0/E3. Co the doi $a*, $v*, $t*.
gen_var:
    sll   $a3, $a0, 2
    li    $a0, 35
    li    $a1, 4
    j     load_i    # phan chung trong gen_const.asm
