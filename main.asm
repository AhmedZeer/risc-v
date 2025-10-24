main:
        add   s0, x0, x0          # s0 = 0x0000
        addi  s1, x0, 0x50        # s1 = 0x0050
        addi  t2, x0, 20          # *** process 20 words ***

OuterLoop:
        beq   t2, x0, Done        # finished?
        lw    a1, 0(s0)           # a1 = numbers[i]

        add   t4, a1, x0          # n  (copy to t4 for CounterLoop)
        add   a0, x0, x0          # count = 0

        jal   ra, CounterLoop

AfterCall:                         # ra lands here
        sw    a0, 0(s1)           # counts[i] = result
        addi  s0, s0, 4           # advance pointers
        addi  s1, s1, 4
        addi  t2, t2, -1          # *** one less to do ***
        jal   x0, OuterLoop

Done:
        jal   x0, end             # all numbers processed

CounterLoop:
        beq   t4, x0, CounterEnd
        addi  t5, t4, -1
        and   t4, t4, t5
        addi  a0, a0, 1
        beq   x0, x0, CounterLoop
CounterEnd:
        jal   x0, AfterCall

end:
