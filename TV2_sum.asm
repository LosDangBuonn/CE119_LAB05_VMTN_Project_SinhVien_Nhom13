.text
# sum: cursor -> factor {(+|-) factor}. $v0=0/E1..E3. Doi $a*, $v*, $t*.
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
