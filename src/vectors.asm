;==========================================================
; vectors.asm - interrupt vector table, STM8S103F3P6
; Each entry is 4 bytes (int = 0x82 + 24-bit address), table at 0x8000.
; IRQn is at 0x8008 + 4*n. Unused entries point to 0x0000.
;==========================================================

        .module vectors

        .globl  reset
        .globl  _tim4_isr

        .area HOME

        int     reset                   ; RESET
        int     0x0000                  ; TRAP
        int     0x0000                  ; IRQ0 TLI
        int     0x0000                  ; IRQ1 AWU
        int     0x0000                  ; IRQ2 CLK
        int     0x0000                  ; IRQ3 EXTI PORTA
        int     0x0000                  ; IRQ4 EXTI PORTB
        int     0x0000                  ; IRQ5 EXTI PORTC
        int     0x0000                  ; IRQ6 EXTI PORTD
        int     0x0000                  ; IRQ7 EXTI PORTE
        int     0x0000                  ; IRQ8 (reserved)
        int     0x0000                  ; IRQ9 (reserved)
        int     0x0000                  ; IRQ10 SPI
        int     0x0000                  ; IRQ11 TIM1 update/overflow
        int     0x0000                  ; IRQ12 TIM1 capture/compare
        int     0x0000                  ; IRQ13 TIM2 update/overflow
        int     0x0000                  ; IRQ14 TIM2 capture/compare
        int     0x0000                  ; IRQ15 (reserved)
        int     0x0000                  ; IRQ16 (reserved)
        int     0x0000                  ; IRQ17 UART1 TX complete
        int     0x0000                  ; IRQ18 UART1 RX full
        int     0x0000                  ; IRQ19 I2C
        int     0x0000                  ; IRQ20 (reserved)
        int     0x0000                  ; IRQ21 (reserved)
        int     0x0000                  ; IRQ22 ADC1
        int     _tim4_isr               ; IRQ23 TIM4 update/overflow
        int     0x0000                  ; IRQ24 FLASH EOP/WR_PG_DIS
        int     0x0000                  ; IRQ25 (reserved)
        int     0x0000                  ; IRQ26 (reserved)
        int     0x0000                  ; IRQ27 (reserved)
        int     0x0000                  ; IRQ28 (reserved)
        int     0x0000                  ; IRQ29 (reserved)
