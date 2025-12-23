CON
    'we're using the demo board clocked at 80 MHz
    _clkmode = xtal1 + pll16x
    _xinfreq = 5_000_000

    DMX_BAUD   = 250_000

    BREAK_US  = 176
    MAB_US    = 12

    DMX_FRAME = 513


    'The standard advises for a typical minimum update time of 22.7ms for 513 slots
    'this boils down to a baudrate of 180_793

    'With a maximum frame rate of 44 updates\s, 44*513*8 = 180_576

OBJ

    '  dbg : "PASDebug"

VAR

    long cog

    long    _bitticks
    long    _sfb
    long    _mba
    long    tx_pin
    long    dmxAPointer
    long    semID

    byte    dmxA[DMX_FRAME]
    byte    dmxB[DMX_FRAME]

PUB Start : okay

    okay := startDMX(1)

PUB StartDMX(txPin) : okay
    _bitticks := clkfreq / DMX_BAUD
    _sfb := clkfreq / 1_000_000 * BREAK_US
    _mba := clkfreq / 1_000_000 * MAB_US
    tx_pin := txPin
    dmxAPointer := @dmxA
    bytefill(@dmxA, 0, DMX_FRAME)
    bytemove(@dmxB, @dmxA, DMX_FRAME)
    stop
    if (semID := locknew) == -1
        'no locks available
    okay := cog := cognew(@entry, @_bitTicks) + 1
    ' dbg.start(31, 30, @_bitTicks)

PUB Stop

  if cog
    cogstop(cog~ - 1)

PUB putActive
    repeat until not lockset(semID)                     
    bytemove(@dmxB, @dmxA, DMX_FRAME)
    lockclr(semID)


PUB putBuffer(address, values) | delta
    byte[@dmxB][address] := values


DAT
                        org     0

entry

' '  --------- Debugger Kernel add this at Entry (Addr 0) ---------
'    long $34FC1202,$6CE81201,$83C120B,$8BC0E0A,$E87C0E03,$8BC0E0A
'    long $EC7C0E05,$A0BC1207,$5C7C0003,$5C7C0003,$7FFC,$7FF8
' '  --------------------------------------------------------------
                        mov     t1, par
                        rdlong  bitticks, t1
                        add     t1, #4

                        rdlong  sfb, t1
                        add     t1, #4

                        rdlong  mba, t1
                        add     t1, #4

                        rdlong  t2, t1                  ' read pin nr
                        mov     txmask, #1              ' shift 1 pinnr times to left
                        shl     txmask, t2
                        add     t1, #4                  ' moving pointer to dmxA

                        rdlong  dmxAPtr, t1             ' storing DMXA
                        add     t1, #4                  ' moving pointer to dmxB

                        rdlong  sem_ID, t1

                        or      outa, txmask            ' setting the output to high
                        or      dira, txmask            ' marking the pin as output

space_for_break         andn    outa, txmask            ' setting the output to low
                        mov     txcnt, cnt
                        add     txcnt, sfb
                        waitcnt txcnt, #0               ' adding space for break to cnt

mark_after_break        or      outa, txmask            ' set output to high
                        mov     txcnt, cnt
                        add     txcnt, mba
                        waitcnt txcnt, #0
                        mov     bytecnt, #0
                        mov     t1, dmxAPtr

transmit                add     bytecnt, #1
:try_lock               lockset sem_ID          wz
        if_nz           jmp     #:try_lock         
                        rdbyte  txdata, dmxAPtr
                        lockclr sem_ID
                        add     dmxAPtr, #1
                        mov     t3, #3
                        shl     t3, #8
                        or      txdata, t3              ' setting 2 stop bits to 1
                        shl     txdata, #2              ' shifting space for mark and start
                        or      txdata, #1              ' setting the mark to one
                        mov     txbits, #12
                        mov     txcnt, cnt

:bit                    shr     txdata, #1      wc
                        muxc    outa, txmask
                        add     txcnt, bitticks
                        waitcnt txcnt, #0
                        djnz    txbits, #:bit

                        mov     t3, #1
                        shl     t3, #9
                        cmp     t3, bytecnt     wc
        if_nc           jmp     #transmit
                        mov     dmxAPtr, t1


mark_for_break          or      outa, txmask
                        mov     txcnt, cnt
                        mov     t2, txcnt
                        add     t2, mba
                        waitcnt t2, #0
                        jmp     #space_for_break


t1                      res     1
t2                      res     1
t3                      res     1

bitticks                res     1
sfb                     res     1
mba                     res     1

dmxAPtr                 res     1
sem_ID                  res     1

bytecnt                 res     1
txcnt                   res     1
txbits                  res     1
txdata                  res     1
txmask                  res     1