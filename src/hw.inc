;==========================================================
; STM8S103F3P6 Hardware Register Definitions
; Bare Metal Project
; Syntax: name = value (sdasstm8). Addresses: check against RM0016.
;==========================================================

;----------------------------
; Stack
;----------------------------
RAM_START = 0x0000
RAM_END = 0x03FF

;----------------------------
; Clock
;----------------------------
CLK_ICKR = 0x50C0
CLK_ECKR = 0x50C1
CLK_CMSR = 0x50C3
CLK_SWR = 0x50C4
CLK_SWCR = 0x50C5
CLK_CKDIVR = 0x50C6
CLK_PCKENR1 = 0x50C7
CLK_PCKENR2 = 0x50CA

;----------------------------
; GPIOA
;----------------------------
PA_ODR = 0x5000
PA_IDR = 0x5001
PA_DDR = 0x5002
PA_CR1 = 0x5003
PA_CR2 = 0x5004

;----------------------------
; GPIOB
;----------------------------
PB_ODR = 0x5005
PB_IDR = 0x5006
PB_DDR = 0x5007
PB_CR1 = 0x5008
PB_CR2 = 0x5009

;----------------------------
; GPIOC
;----------------------------
PC_ODR = 0x500A
PC_IDR = 0x500B
PC_DDR = 0x500C
PC_CR1 = 0x500D
PC_CR2 = 0x500E

;----------------------------
; GPIOD
;----------------------------
PD_ODR = 0x500F
PD_IDR = 0x5010
PD_DDR = 0x5011
PD_CR1 = 0x5012
PD_CR2 = 0x5013

;----------------------------
; FLASH
;----------------------------
FLASH_CR1 = 0x505A
FLASH_CR2 = 0x505B
FLASH_NCR2 = 0x505C
FLASH_FPR = 0x505D
FLASH_NFPR = 0x505E
FLASH_IAPSR = 0x505F
FLASH_PUKR = 0x5062
FLASH_DUKR = 0x5064

;----------------------------
; TIM1
;----------------------------
TIM1_CR1 = 0x5250
TIM1_IER = 0x5254
TIM1_SR1 = 0x5255
TIM1_PSCRH = 0x5260
TIM1_PSCRL = 0x5261
TIM1_ARRH = 0x5262
TIM1_ARRL = 0x5263
TIM1_CCR1H = 0x5265
TIM1_CCR1L = 0x5266
TIM1_CCMR1 = 0x5258
TIM1_CCER1 = 0x525C
TIM1_BKR = 0x526D

;----------------------------
; TIM2
;----------------------------
TIM2_CR1 = 0x5300
TIM2_IER = 0x5303
TIM2_SR1 = 0x5304
TIM2_SR2 = 0x5305
TIM2_EGR = 0x5306
TIM2_CCMR1 = 0x5307
TIM2_CCER1 = 0x530A
TIM2_CNTRH = 0x530C
TIM2_CNTRL = 0x530D
TIM2_PSCR = 0x530E
TIM2_ARRH = 0x530F
TIM2_ARRL = 0x5310
TIM2_CCR1H = 0x5311
TIM2_CCR1L = 0x5312

;----------------------------
; TIM4 (8-bit basic timer)
;----------------------------
TIM4_CR1        = 0x5340
TIM4_IER        = 0x5343
TIM4_SR         = 0x5344
TIM4_EGR        = 0x5345
TIM4_CNTR       = 0x5346
TIM4_PSCR       = 0x5347
TIM4_ARR        = 0x5348
