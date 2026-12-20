.text
# read_number: cursor o chu so dau. $v0=0/E2, $v1=n. Doi $a*, $v*, $t*.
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
