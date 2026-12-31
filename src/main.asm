;==========================================================
; main.asm - 8-bit PWM sine melody on PD4 (TIM2_CH1)
;
; "London Bridge Is Falling Down" (traditional), looped.
; TIM4 interrupt at 8 kHz = sample rate.
; TIM2 PWM: 16 MHz / 256 = 62.5 kHz carrier, duty = sample (0..255).
; Sample = waveform(phase MSB), scaled by a decaying envelope.
; Each pass of the melody uses the next waveform: sine, triangle, saw, square.
; Melody table entry (3 bytes): phase step MSB, LSB, length in eighths.
; Step 0 = rest. Step = f * 65536 / 8000.
;
; Output filter: PD4 -> 1 kohm -> node (10 nF to GND) -> 1 uF -> amplifier.
;==========================================================

        .module main
        .include "src/hw.inc"

        .globl  _main
        .globl  _tim4_isr

EIGHTH     = 2400               ; samples per eighth note (0.3 s)
MELODY_LEN = 75                 ; bytes in melody table

        .area DATA
_phase: .ds     2               ; 16-bit phase accumulator
_step:  .ds     2               ; current phase step (0 = rest)
_ncnt:  .ds     2               ; samples left in current note
_mptr:  .ds     2               ; byte offset into melody table
_env:   .ds     1               ; envelope 255..0
_envdiv:.ds     1               ; envelope divider (0..15)
_tmp:   .ds     1
_wave:  .ds     1               ; 0 sine, 1 triangle, 2 saw, 3 square

        .area CODE

_main::
        clr     CLK_CKDIVR              ; HSI 16 MHz, no dividers

        ; variables
        clrw    X
        ldw     _phase, X
        ldw     _step, X
        ldw     _mptr, X
        incw    X
        ldw     _ncnt, X                ; 1 -> first ISR loads note 0
        clr     _env
        clr     _envdiv
        clr     _wave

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

        ; phase += step
        ldw     X, _phase
        addw    X, _step
        ldw     _phase, X

        ; A = waveform(phase MSB), selected by _wave: 0 sine, 1 triangle, 2 saw, 3 square
        ld      A, _wave
        jreq    w_sine
        dec     A
        jreq    w_tri
        dec     A
        jreq    w_saw
        ; square (soft: 0x40 / 0xC0)
        ld      A, _phase
        and     A, #0x80
        jreq    sq_lo
        ld      A, #0xC0
        jra     w_done
sq_lo:
        ld      A, #0x40
        jra     w_done
w_sine:
        ld      A, _phase
        clrw    X
        ld      XL, A
        ld      A, (_sine, X)
        jra     w_done
w_tri:
        ld      A, _phase
        jrpl    tri_up
        cpl     A
tri_up:
        sll     A                       ; 0..254
        jra     w_done
w_saw:
        ld      A, _phase
w_done:

        ; X = A * env, take the high byte
        clrw    X
        ld      XL, A
        ld      A, _env
        mul     X, A
        ld      A, XH
        ld      _tmp, A

        ; sample = hi + (255 - env) / 2  (centres the wave as env falls)
        ld      A, #255
        sub     A, _env
        srl     A
        add     A, _tmp

        clr     TIM2_CCR1H
        ld      TIM2_CCR1L, A

        ; envelope: minus 1 every 16 samples
        ld      A, _envdiv
        inc     A
        and     A, #0x0F
        ld      _envdiv, A
        jrne    no_dec
        ld      A, _env
        jreq    no_dec
        dec     A
        ld      _env, A
no_dec:
        ; next note when the current one has run out
        ldw     X, _ncnt
        decw    X
        ldw     _ncnt, X
        jrne    done
        call    next_note
done:
        iret

; Load the next melody entry: step, length, envelope. Uses A, X, Y.
next_note:
        ldw     X, _mptr
        ld      A, (_melody, X)
        ld      _step, A
        ld      A, (_melody+1, X)
        ld      _step+1, A
        ld      A, _step
        or      A, _step+1
        jrne    voiced
        clr     _env                    ; rest
        jra     len
voiced:
        mov     _env, #255
len:
        ld      A, (_melody+2, X)       ; length in eighths (>= 1)
        ldw     Y, #0
mul_loop:
        addw    Y, #EIGHTH
        dec     A
        jrne    mul_loop
        ldw     _ncnt, Y

        addw    X, #3                   ; advance, wrap at the end
        cpw     X, #MELODY_LEN
        jrult   keep
        clrw    X
        ld      A, _wave                ; next pass, next waveform
        inc     A
        and     A, #3
        ld      _wave, A
keep:
        ldw     _mptr, X
        ret

_melody:
        .db     0x0C, 0x8B, 3              ; G 3
        .db     0x0E, 0x14, 1              ; A 1
        .db     0x0C, 0x8B, 2              ; G 2
        .db     0x0B, 0x2D, 2              ; F 2
        .db     0x0A, 0x8C, 2              ; E 2
        .db     0x0B, 0x2D, 2              ; F 2
        .db     0x0C, 0x8B, 4              ; G 4
        .db     0x09, 0x66, 2              ; D 2
        .db     0x0A, 0x8C, 2              ; E 2
        .db     0x0B, 0x2D, 4              ; F 4
        .db     0x0A, 0x8C, 2              ; E 2
        .db     0x0B, 0x2D, 2              ; F 2
        .db     0x0C, 0x8B, 4              ; G 4
        .db     0x0C, 0x8B, 3              ; G 3
        .db     0x0E, 0x14, 1              ; A 1
        .db     0x0C, 0x8B, 2              ; G 2
        .db     0x0B, 0x2D, 2              ; F 2
        .db     0x0A, 0x8C, 2              ; E 2
        .db     0x0B, 0x2D, 2              ; F 2
        .db     0x0C, 0x8B, 4              ; G 4
        .db     0x09, 0x66, 2              ; D 2
        .db     0x0C, 0x8B, 2              ; G 2
        .db     0x0A, 0x8C, 2              ; E 2
        .db     0x08, 0x5F, 4              ; C 4
        .db     0x00, 0x00, 4              ; rest 4

; 256-point sine, unsigned 8-bit, centre 128
_sine:
        .db     0x80, 0x83, 0x86, 0x89, 0x8C, 0x8F, 0x92, 0x95, 0x98, 0x9B, 0x9E, 0xA2, 0xA5, 0xA7, 0xAA, 0xAD
        .db     0xB0, 0xB3, 0xB6, 0xB9, 0xBC, 0xBE, 0xC1, 0xC4, 0xC6, 0xC9, 0xCB, 0xCE, 0xD0, 0xD3, 0xD5, 0xD7
        .db     0xDA, 0xDC, 0xDE, 0xE0, 0xE2, 0xE4, 0xE6, 0xE8, 0xEA, 0xEB, 0xED, 0xEE, 0xF0, 0xF1, 0xF3, 0xF4
        .db     0xF5, 0xF6, 0xF8, 0xF9, 0xFA, 0xFA, 0xFB, 0xFC, 0xFD, 0xFD, 0xFE, 0xFE, 0xFE, 0xFF, 0xFF, 0xFF
        .db     0xFF, 0xFF, 0xFF, 0xFF, 0xFE, 0xFE, 0xFE, 0xFD, 0xFD, 0xFC, 0xFB, 0xFA, 0xFA, 0xF9, 0xF8, 0xF6
        .db     0xF5, 0xF4, 0xF3, 0xF1, 0xF0, 0xEE, 0xED, 0xEB, 0xEA, 0xE8, 0xE6, 0xE4, 0xE2, 0xE0, 0xDE, 0xDC
        .db     0xDA, 0xD7, 0xD5, 0xD3, 0xD0, 0xCE, 0xCB, 0xC9, 0xC6, 0xC4, 0xC1, 0xBE, 0xBC, 0xB9, 0xB6, 0xB3
        .db     0xB0, 0xAD, 0xAA, 0xA7, 0xA5, 0xA2, 0x9E, 0x9B, 0x98, 0x95, 0x92, 0x8F, 0x8C, 0x89, 0x86, 0x83
        .db     0x80, 0x7C, 0x79, 0x76, 0x73, 0x70, 0x6D, 0x6A, 0x67, 0x64, 0x61, 0x5D, 0x5A, 0x58, 0x55, 0x52
        .db     0x4F, 0x4C, 0x49, 0x46, 0x43, 0x41, 0x3E, 0x3B, 0x39, 0x36, 0x34, 0x31, 0x2F, 0x2C, 0x2A, 0x28
        .db     0x25, 0x23, 0x21, 0x1F, 0x1D, 0x1B, 0x19, 0x17, 0x15, 0x14, 0x12, 0x11, 0x0F, 0x0E, 0x0C, 0x0B
        .db     0x0A, 0x09, 0x07, 0x06, 0x05, 0x05, 0x04, 0x03, 0x02, 0x02, 0x01, 0x01, 0x01, 0x00, 0x00, 0x00
        .db     0x00, 0x00, 0x00, 0x00, 0x01, 0x01, 0x01, 0x02, 0x02, 0x03, 0x04, 0x05, 0x05, 0x06, 0x07, 0x09
        .db     0x0A, 0x0B, 0x0C, 0x0E, 0x0F, 0x11, 0x12, 0x14, 0x15, 0x17, 0x19, 0x1B, 0x1D, 0x1F, 0x21, 0x23
        .db     0x25, 0x28, 0x2A, 0x2C, 0x2F, 0x31, 0x34, 0x36, 0x39, 0x3B, 0x3E, 0x41, 0x43, 0x46, 0x49, 0x4C
        .db     0x4F, 0x52, 0x55, 0x58, 0x5A, 0x5D, 0x61, 0x64, 0x67, 0x6A, 0x6D, 0x70, 0x73, 0x76, 0x79, 0x7C
