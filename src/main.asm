;==========================================================
; main.asm - first template: 440 Hz square wave on PC5
; TIM4 interrupt at 8 kHz, 16-bit phase accumulator.
; PC5 is push-pull (PB4/PB5 are true open-drain on this chip).
; To change the pin, edit the three AUDIO_* lines below.
;==========================================================

        .module main
        .include "src/hw.inc"

        .globl  _main
        .globl  _tim4_isr

AUDIO_ODR = PC_ODR
AUDIO_DDR = PC_DDR
AUDIO_CR1 = PC_CR1
AUDIO_BIT = 5

; step = f * 65536 / 8000; for 440 Hz: 3605 (440.06 Hz)
PHASE_STEP = 3605

        .area DATA
_phase:
        .ds     2

        .area CODE

_main::
        clr     CLK_CKDIVR              ; HSI 16 MHz, no dividers

        bset    AUDIO_DDR, #AUDIO_BIT   ; output
        bset    AUDIO_CR1, #AUDIO_BIT   ; push-pull

        mov     TIM4_PSCR, #4           ; 16 MHz / 2^4 = 1 MHz
        mov     TIM4_ARR,  #124         ; 1 MHz / 125 = 8 kHz
        mov     TIM4_IER,  #0x01        ; update interrupt
        mov     TIM4_CR1,  #0x01        ; start

        rim                             ; enable interrupts
idle:
        wfi
        jra     idle

_tim4_isr::
        bres    TIM4_SR, #0             ; clear UIF
        ldw     X, _phase
        addw    X, #PHASE_STEP
        ldw     _phase, X
        tnzw    X                       ; N = bit 15
        jrmi    high
        bres    AUDIO_ODR, #AUDIO_BIT
        iret
high:
        bset    AUDIO_ODR, #AUDIO_BIT
        iret
