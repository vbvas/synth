;==========================================================
; bytebeat.asm - classic 8-bit bytebeat on PD4 (TIM2_CH1 PWM)
;
; TIM4 interrupt at 8 kHz = sample rate; t counts samples (16 bit).
; Output = low 8 bits of the formula, written to the PWM duty.
; The formula changes every 65536 samples (8.2 s):
;   0:  t*(42&t>>10)          (from bytebeat/main.c)
;   1:  t*(t>>8)
;   2:  t&t>>8
;   3:  t*(t>>5|t>>8)
; Only the low byte matters, so everything is 8-bit math:
;   tH = t>>8 = MSB, tL = LSB.  t*(x) mod 256 = (tL * x) mod 256.
;
; Output filter: PD4 -> 1 kohm -> node (10 nF to GND) -> 1 uF -> amplifier.
;==========================================================

        .module bytebeat
        .include "src/hw.inc"

        .globl  _main
        .globl  _tim4_isr

        .area DATA
_t:     .ds     2               ; sample counter, MSB first
_form:  .ds     1               ; formula number 0..3
_tmp:   .ds     1

        .area CODE

_main::
        clr     CLK_CKDIVR              ; HSI 16 MHz, no dividers

        clrw    X
        ldw     _t, X
        clr     _form

        ; PD4 = TIM2_CH1, push-pull
        bset    PD_DDR, #4
        bset    PD_CR1, #4

        ; TIM2: PWM mode 1 on CH1, period 256 ticks of 16 MHz
        mov     TIM2_PSCR, #0
        mov     TIM2_ARRH, #0
        mov     TIM2_ARRL, #255
        clr     TIM2_CCR1H
        mov     TIM2_CCR1L, #128
        mov     TIM2_CCMR1, #0x68       ; OC1M = 110 (PWM1), OC1PE = 1
        mov     TIM2_CCER1, #0x01       ; CC1E = 1, active high
        mov     TIM2_CR1,  #0x01        ; start

        ; TIM4: 16 MHz / 2^4 = 1 MHz, ARR = 124 -> 8 kHz
        mov     TIM4_PSCR, #4
        mov     TIM4_ARR,  #124
        mov     TIM4_IER,  #0x01
        mov     TIM4_CR1,  #0x01

        rim
idle:
        wfi
        jra     idle

_tim4_isr::
        bres    TIM4_SR, #0             ; clear UIF

        ; t++, next formula when t wraps to 0
        ldw     X, _t
        incw    X
        ldw     _t, X
        jrne    sel
        ld      A, _form
        inc     A
        and     A, #3
        ld      _form, A
sel:
        ld      A, _form
        jreq    f0
        dec     A
        jreq    f1
        dec     A
        jreq    f2

        ; 3: t*(t>>5|t>>8)   factor low byte = (tH<<3 | tL>>5) | tH
f3:
        ld      A, _t
        sll     A
        sll     A
        sll     A
        ld      _tmp, A
        ld      A, _t+1
        srl     A
        srl     A
        srl     A
        srl     A
        srl     A
        or      A, _tmp
        or      A, _t
        ld      _tmp, A
        ld      A, _t+1
        ld      XL, A
        ld      A, _tmp
        mul     X, A
        ld      A, XL
        jra     out

        ; 0: t*(42&t>>10)   t>>10 = tH>>2
f0:
        ld      A, _t
        srl     A
        srl     A
        and     A, #42
        ld      _tmp, A
        ld      A, _t+1
        ld      XL, A
        ld      A, _tmp
        mul     X, A
        ld      A, XL
        jra     out

        ; 1: t*(t>>8)
f1:
        ld      A, _t+1
        ld      XL, A
        ld      A, _t
        mul     X, A
        ld      A, XL
        jra     out

        ; 2: t&t>>8
f2:
        ld      A, _t+1
        and     A, _t

out:
        clr     TIM2_CCR1H
        ld      TIM2_CCR1L, A
        iret
