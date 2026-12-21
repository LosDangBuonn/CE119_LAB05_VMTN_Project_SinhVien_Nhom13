.text
# peek: bo qua dau cach va xem ky tu hien tai.
# Vao: cursor tro den vi tri dang doc.
# Ra: $v0 = ma ASCII cua ky tu, chua doc qua ky tu do.
# Doi: $t0, $t1, $v0, cursor.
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
