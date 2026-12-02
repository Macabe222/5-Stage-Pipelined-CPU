#  Fall 2026
#  ECE369A - vbsme, optimized for the 5-stage pipeline (competition version)
#
#  Same circular search pattern and tie-breaking as vbsme_competition.s
#  ("strictly less than" keeps the first minimum found).
#
#  Requires a 4x4 window (the competition size). Frame size is read from asize.
#
#  Speed-ups versus the previous version:
#   1. SAD row loop fully unrolled (fixed offsets 0/4/8/12).
#   2. All 16 window pixels kept in registers: one lw + absd + sub per pixel.
#   3. SAD inlined (no jal/jr, no per-call asize loads, no mul per position);
#      a running frame pointer moves +4 / +W4 / -4 / -W4 per position.
#   4. Running value r = best - partialSAD, so "sum >= best" is just blez r
#      (no slt). Branch directions chosen to match the predictor
#      (backward = predicted taken, forward = predicted not taken).
#   5. One bne per position closes the loop; leg bookkeeping happens only at
#      corners. Row/col of the best block are computed once at the end.
#
#  Register map
#   window  : row0 $t0-$t3 | row1 $t4-$t7 | row2 $t8 $t9 $a3 $at | row3 $k0 $k1 $gp $fp
#   $s0 p     (address of current block's top-left pixel)
#   $s1 end   (p value of the last position in this leg)
#   $s2 step  (+4 right, +W4 down, -4 left, -W4 up)
#   $s3 best SAD (testbench MinSAD)
#   $s4 hl    (horizontal leg length)     $s5 vl (vertical leg length)
#   $s6 q     (row pointer inside block)  $s7 W4 (frame width * 4)
#   $sp bestp (p of the best block)       $a0 r  (best - partial SAD)
#   $a1 frame base                        $a2, $ra temporaries
#   $v0/$v1 written only at the end (row, col)

.text
.globl main

main:
    addi    $a0, $zero, 0           # &asize
    addi    $a1, $zero, 16          # &frame
    addi    $a2, $zero, 16400       # &window

vbsme:
    lw      $s4, 4($a0)             # frame cols  (j)
    lw      $s5, 0($a0)             # frame rows  (i)
    lw      $ra, 12($a0)            # window cols (l)
    lw      $sp, 8($a0)             # window rows (k)
    sll     $s7, $s4, 2             # W4 = j*4
    sub     $s4, $s4, $ra           # j - l
    sub     $s5, $s5, $sp           # vl = i - k     (first down leg)
    addi    $s4, $s4, 1             # hl = j - l + 1 (first right leg, incl. (0,0))

    # window -> registers
    lw      $t0, 0($a2)
    lw      $t1, 4($a2)
    lw      $t2, 8($a2)
    lw      $t3, 12($a2)
    lw      $t4, 16($a2)
    lw      $t5, 20($a2)
    lw      $t6, 24($a2)
    lw      $t7, 28($a2)
    lw      $t8, 32($a2)
    lw      $t9, 36($a2)
    lw      $a3, 40($a2)
    lw      $at, 44($a2)
    lw      $k0, 48($a2)
    lw      $k1, 52($a2)
    lw      $gp, 56($a2)
    lw      $fp, 60($a2)

    addi    $s3, $zero, -1
    srl     $s3, $s3, 1             # best = 0x7FFFFFFF
    addi    $s2, $zero, 4           # step = right
    addi    $s0, $a1, -4            # p = base - 4 (first move lands on (0,0))
    add     $sp, $a1, $zero         # bestp = base
    add     $a2, $s4, $zero         # len = hl

leg_start:                          # $a2 = number of moves in this leg
    mul     $ra, $a2, $s2           # len * step
    blez    $a2, search_done        # no moves left -> spiral finished
    add     $s1, $s0, $ra           # end = p + len*step
    j       top

head:                               # backward-branch target for early rejects
    beq     $s0, $s1, leg_done

top:
    add     $s0, $s0, $s2           # p += step

    # ---- row 0 ----
    lw      $a2, 0($s0)
    lw      $ra, 4($s0)
    absd    $a2, $a2, $t0
    sub     $a0, $s3, $a2           # r = best - |d|
    lw      $a2, 8($s0)
    absd    $ra, $ra, $t1
    sub     $a0, $a0, $ra
    lw      $ra, 12($s0)
    absd    $a2, $a2, $t2
    sub     $a0, $a0, $a2
    absd    $ra, $ra, $t3
    sub     $a0, $a0, $ra
    add     $s6, $s0, $s7           # q = p + W4 (also fills the branch slot)
    blez    $a0, head               # SAD >= best: reject (backward, predicted taken)

    # ---- row 1 ----
    lw      $a2, 0($s6)
    lw      $ra, 4($s6)
    absd    $a2, $a2, $t4
    sub     $a0, $a0, $a2
    lw      $a2, 8($s6)
    absd    $ra, $ra, $t5
    sub     $a0, $a0, $ra
    lw      $ra, 12($s6)
    absd    $a2, $a2, $t6
    sub     $a0, $a0, $a2
    absd    $ra, $ra, $t7
    sub     $a0, $a0, $ra
    add     $s6, $s6, $s7
    blez    $a0, tail               # reject (forward, predicted not taken)

    # ---- row 2 ----
    lw      $a2, 0($s6)
    lw      $ra, 4($s6)
    absd    $a2, $a2, $t8
    sub     $a0, $a0, $a2
    lw      $a2, 8($s6)
    absd    $ra, $ra, $t9
    sub     $a0, $a0, $ra
    lw      $ra, 12($s6)
    absd    $a2, $a2, $a3
    sub     $a0, $a0, $a2
    absd    $ra, $ra, $at
    sub     $a0, $a0, $ra
    add     $s6, $s6, $s7
    blez    $a0, tail               # reject (forward, predicted not taken)

    # ---- row 3 ----
    lw      $a2, 0($s6)
    lw      $ra, 4($s6)
    absd    $a2, $a2, $k0
    sub     $a0, $a0, $a2
    lw      $a2, 8($s6)
    absd    $ra, $ra, $k1
    sub     $a0, $a0, $ra
    lw      $ra, 12($s6)
    absd    $a2, $a2, $gp
    sub     $a0, $a0, $a2
    absd    $ra, $ra, $fp
    sub     $a0, $a0, $ra
    blez    $a0, head               # not a new minimum (backward, predicted taken)

    # ---- new minimum (rare) ----
    sub     $s3, $s3, $a0           # best = best - r = this SAD
    add     $sp, $s0, $zero         # bestp = p

tail:
    bne     $s0, $s1, top           # next position in this leg (predicted taken)

leg_done:                           # corner: pick next direction and length
    addi    $a2, $zero, 4
    addi    $ra, $zero, -4
    beq     $s2, $a2, was_right
    beq     $s2, $s7, was_down
    beq     $s2, $ra, was_left
was_up:
    addi    $s5, $s5, -1            # vl--
    addi    $s2, $zero, 4           # -> right
    add     $a2, $s4, $zero         # len = hl
    j       leg_start
was_right:
    addi    $s4, $s4, -1            # hl--
    add     $s2, $s7, $zero         # -> down
    add     $a2, $s5, $zero         # len = vl
    j       leg_start
was_down:
    addi    $s5, $s5, -1            # vl--
    addi    $s2, $zero, -4          # -> left
    add     $a2, $s4, $zero         # len = hl
    j       leg_start
was_left:
    addi    $s4, $s4, -1            # hl--
    sub     $s2, $zero, $s7         # -> up
    add     $a2, $s5, $zero         # len = vl
    j       leg_start

search_done:                        # bestp -> (row, col)
    sub     $a2, $sp, $a1           # byte offset of best block
    addi    $a0, $zero, 0           # row counter
row_loop:
    slt     $ra, $a2, $s7           # offset < W4 ?
    addi    $s6, $a0, 0             # (fills the branch slot) candidate row
    bne     $ra, $zero, row_found
    sub     $a2, $a2, $s7
    addi    $a0, $a0, 1
    j       row_loop
row_found:
    add     $v0, $s6, $zero         # row
    srl     $v1, $a2, 2             # col

exit:
    j       exit
