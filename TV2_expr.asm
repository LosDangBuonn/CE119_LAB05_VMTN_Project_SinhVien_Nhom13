.text
# expr: cursor -> sum {& sum}. $v0=0/E1..E3. Doi $a*, $v*, $t*.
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
