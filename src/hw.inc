;==========================================================
; STM8S103F3P6 Hardware Register Definitions
; Bare Metal Project
;==========================================================

;----------------------------
; Stack
;----------------------------
RAM_START       equ     0x0000
RAM_END         equ     0x03FF

;----------------------------
; Clock
;----------------------------
CLK_ICKR        equ     0x50C0
CLK_ECKR        equ     0x50C1
CLK_CMSR        equ     0x50C3
CLK_SWR         equ     0x50C4
CLK_SWCR        equ     0x50C5
CLK_CKDIVR      equ     0x50C6
CLK_PCKENR1     equ     0x50C7
CLK_PCKENR2     equ     0x50CA

;----------------------------
; GPIOA
;----------------------------
PA_ODR          equ     0x5000
PA_IDR          equ     0x5001
PA_DDR          equ     0x5002
PA_CR1          equ     0x5003
PA_CR2          equ     0x5004

;----------------------------
; GPIOB
;----------------------------
PB_ODR          equ     0x5005
PB_IDR          equ     0x5006
PB_DDR          equ     0x5007
PB_CR1          equ     0x5008
PB_CR2          equ     0x5009

;----------------------------
; GPIOC
;----------------------------
PC_ODR          equ     0x500A
PC_IDR          equ     0x500B
PC_DDR          equ     0x500C
PC_CR1          equ     0x500D
PC_CR2          equ     0x500E

;----------------------------
; GPIOD
;----------------------------
PD_ODR          equ     0x500F
PD_IDR          equ     0x5010
PD_DDR          equ     0x5011
PD_CR1          equ     0x5012
PD_CR2          equ     0x5013

;----------------------------
; FLASH
;----------------------------
FLASH_CR1       equ     0x505A
FLASH_CR2       equ     0x505B
FLASH_NCR2      equ     0x505C
FLASH_FPR       equ     0x505D
FLASH_NFPR      equ     0x505E
FLASH_IAPSR     equ     0x505F
FLASH_PUKR      equ     0x5062
FLASH_DUKR      equ     0x5064

;----------------------------
; TIM1
;----------------------------
TIM1_CR1        equ     0x5250
TIM1_IER        equ     0x5254
TIM1_SR1        equ     0x5255
TIM1_PSCRH      equ     0x5260
TIM1_PSCRL      equ     0x5261
TIM1_ARRH       equ     0x5262
TIM1_ARRL       equ     0x5263
TIM1_CCR1H      equ     0x5265
TIM1_CCR1L      equ     0x5266
TIM1_CCMR1      equ     0x5258
TIM1_CCER1      equ     0x525C
TIM1_BKR        equ     0x526D

;----------------------------
; TIM2
;----------------------------
TIM2_CR1        equ     0x5300
TIM2_IER        equ     0x5303
TIM2_SR1        equ     0x5304
TIM2_EGR        equ     0x5305
TIM2_CNTRH      equ     0x530C
TIM2_CNTRL      equ     0x530D
TIM2_PSCR       equ     0x530E
TIM2_ARRH       equ     0x530F
TIM2_ARRL       equ     0x5310
TIM2_CCR1H      equ     0x5311
TIM2_CCR1L      equ     0x5312
