.text
# peek: cursor -> $v0 = ky tu chua doc. Doi $t0, $t1, $v0.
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
