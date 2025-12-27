CON
    'we're using the demo board clocked at 80 MHz
    _clkmode = xtal1 + pll16x
    _xinfreq = 5_000_000

    DMX_BAUD   = 250_000

    BREAK_US  = 90
    MAB_US    = 12

    DMX_FRAME = 513

OBJ
    ser : "Parallax Serial Terminal"
    ' dbg : "PASDebug"

VAR

    long cog

    long    _bitticks
    long    _sfb
    long    _mba
    long    tx_pin
    long    rx_pin
    long    dmxTPointer
    long    dmxRPointer
    long    semID

    byte    dmxA[DMX_FRAME]
    byte    dmxB[DMX_FRAME]
    byte    dmxR[DMX_FRAME]

PUB Start : okay
    ser.start(115200)
    okay := startDMX(1, 8)

PUB StartDMX(txPin, rxPin) : okay | us1

    us1 := clkfreq / 1_000_000
    _bitticks := clkfreq / DMX_BAUD
    _sfb := us1 * BREAK_US
    _mba := us1 * MAB_US
    tx_pin := txPin
    rx_pin := rxPin
    dmxTPointer := @dmxA
    dmxRPointer := @dmxR
    bytefill(@dmxA, 0, DMX_FRAME)
    bytemove(@dmxB, @dmxA, DMX_FRAME)
    bytemove(@dmxR, @dmxB, DMX_FRAME)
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
    bytemove(@dmxA, @dmxB, DMX_FRAME)
    lockclr(semID)

PUB putBuffer(address, values) | delta
    byte[@dmxB][address] := values

PUB putReceive | i
    ' ser.Str(String(ser#LF, ser#NL, ser#NL))
    ' repeat i from 0 to DMX_FRAME -1
    repeat until not lockset(semID)
    ' ser.hex(dmxR[i],2)
    bytemove(@dmxA, @dmxR, DMX_FRAME)
    lockclr(semID)


DAT
                        org     0

entry

'  '  --------- Debugger Kernel add this at Entry (Addr 0) ---------
'     long $34FC1202,$6CE81201,$83C120B,$8BC0E0A,$E87C0E03,$8BC0E0A
'     long $EC7C0E05,$A0BC1207,$5C7C0003,$5C7C0003,$7FFC,$7FF8
'  '  --------------------------------------------------------------
                        mov     t1, par
                        rdlong  bitticks, t1
                        add     t1, #4

                        rdlong  sfb, t1
                        add     t1, #4

                        rdlong  mba, t1
                        add     t1, #4

                        rdlong  t2, t1                  ' read txpin nr
                        mov     txmask, #1              ' shift 1 pinnr times to left
                        shl     txmask, t2
                        add     t1, #4                  ' moving pointer to rxpin

                        rdlong  t2, t1                  ' read txpin nr
                        mov     rxmask, #1              ' shift 1 pinnr times to left
                        shl     rxmask, t2
                        add     t1, #4                  ' moving pointer to dmxTx pointer

                        rdlong  dmxTxPtr, t1            ' storing dmxTx
                        add     t1, #4                  ' moving pointer to dmxRx

                        rdlong  dmxRxPtr, t1
                        add     t1, #4

                        rdlong  sem_ID, t1

                        or      outa, txmask            ' setting the output to high
                        mov     t1, #0
                        or      t1, txmask
                        or      t1, #$8
                        or      dira, t1                ' marking the pin as output

                        mov     txcode, #transmit       ' co-op init

receive                 jmpret  rxcode, txcode          ' run txcode, return to receive+1
                        
                        test    rxmask, ina     wc      ' test for low transition, starting break
        if_c            jmp     #receive                
                        mov     rxcnt, cnt
                        add     rxcnt, sfb

sfb_check               jmpret  rxcode, txcode
                        
                        test    rxmask, ina     wc      ' test for high transition, ending space for break
        if_c            jmp     #receive                ' if detected before jmp, too soon and retry
                        mov     t2, rxcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #sfb_check              ' wait for space for break to end
                                                        ' if it elapsed we can check for the high transition
:eosfb_check            jmpret  rxcode, txcode

                        test    rxmask, ina     wc      ' test for end of break   
        if_nc           jmp     #:eosfb_check     
                        mov     rxcnt, cnt
                        add     rxcnt, mba

rmba_check              jmpret  rxcode, txcode

                        test    rxmask, ina     wc      ' test for low transition, starting sync packet
        if_nc           jmp     #receive                ' low transition detected before timer ended ==> retry
                        mov     t2, rxcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #rmba_check             ' wait for mba to end

:eobrmba_check          jmpret  rxcode, txcode

                        test    rxmask, ina     wc      ' test for low transition, starting sync packet
        if_c            jmp     #:eobrmba_check         ' low transition marks start


                        
                        mov     rxbytecnt, #0
                        mov     t4, dmxRxPtr
                        
receivebyte             jmpret  rxcode, txcode

                        test    rxmask, ina     wc      ' start of next byte, starting with start bit (low)
        if_c            jmp     #receivebyte

                        mov     rxbits, #8
                        mov     rxcnt, bitticks         
                        shr     rxcnt, #1               ' shifting right to sample in half of bit period
                        add     rxcnt, cnt

:bit                    add     rxcnt, bitticks         ' ready next bit period

:wait                   jmpret  rxcode, txcode

                        mov     t2, rxcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #:wait

                        ' or      outa, #$8                       
                        test    rxmask, ina     wc
                        rcr     rxdata, #1              ' rotate c right in rxdata
                        ' andn    outa, #$8
                        djnz    rxbits, #:bit

                        shr     rxdata, #32-8          
                        and     rxdata, #$FF

                                    
:try_lock               lockset sem_ID          wz
        if_nz           jmp     #:try_lock
                        wrbyte  rxdata, t4
                        lockclr sem_ID
                        add     t4, #1
                        add     rxbytecnt, #1
                        mov     t3, #1
                        shl     t3, #9
                        cmp     t3, rxbytecnt   wc      ' c if 512 < rxbytecnt
        if_nc           jmp     #receivebyte

                        jmp     #receive                ' all bytes received, go to next frame

transmit                jmpret  txcode, rxcode          ' run rxcode, return to transmit+1
                        ' jmp     #transmit
                        andn    outa, txmask            ' setting the output to low
                        mov     txcnt, cnt
                        add     txcnt, sfb

:wait                   jmpret  txcode, rxcode

                        mov     t2, txcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #:wait

tmba                    or      outa, txmask            ' set output to high
                        mov     txcnt, cnt
                        add     txcnt, mba

:wait                   jmpret  txcode, rxcode

                        mov     t2, txcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #:wait

                        mov     txbytecnt, #0
                        mov     t1, dmxTxPtr

sendbyte                add     txbytecnt, #1
:try_lock               lockset sem_ID          wz
        if_nz           jmp     #:try_lock
                        rdbyte  txdata, dmxTxPtr
                        lockclr sem_ID
                        add     dmxTxPtr, #1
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

:wait                   jmpret  txcode, rxcode

                        mov     t2, txcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #:wait

                        djnz    txbits, #:bit

                        mov     t3, #1
                        shl     t3, #9
                        cmp     t3, txbytecnt     wc
        if_nc           jmp     #sendbyte
                        mov     dmxTxPtr, t1


tmfb                    or      outa, txmask
                        mov     txcnt, cnt
                        mov     t2, txcnt
                        add     t2, mba

:wait                   jmpret  txcode, rxcode

                        mov     t2, txcnt
                        sub     t2, cnt
                        cmps    t2, #0          wc
        if_nc           jmp     #:wait

                        jmp     #transmit


t1                      res     1
t2                      res     1
t3                      res     1
t4                      res     1

bitticks                res     1
sfb                     res     1
mba                     res     1

dmxTxPtr                res     1
dmxRxPtr                res     1
sem_ID                  res     1

txbytecnt               res     1
rxbytecnt               res     1

txcnt                   res     1
txbits                  res     1
txdata                  res     1
txmask                  res     1
txcode                  res     1

rxcnt                   res     1
rxbits                  res     1
rxdata                  res     1
rxmask                  res     1
rxcode                  res     1

                        fit $1f4