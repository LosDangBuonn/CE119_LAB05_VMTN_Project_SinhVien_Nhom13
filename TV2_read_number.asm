.text
# read_number: doc mot so nguyen tu chuoi.
# Vao: cursor tro den chu so dau tien.
# Ra: $v0 = 0, $v1 = gia tri doc duoc. Qua 32767 thi bao E2.
# Doi: $t0..$t3, $v0, $v1, cursor. Khi loi doi them $a0, $a1.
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
    srl   $t2, $v1, 15      # n > 32767
    bne   $t2, $zero, num_error
    addiu $t0, $t0, 1
    j     num_loop
num_done:
    sw    $t0, cursor
    move  $v0, $zero
    jr    $ra
num_error:
    li    $a0, 2
    lw    $a1, cursor       # van o chu so dau
    j     set_error
