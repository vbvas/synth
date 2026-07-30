AS       = sdasstm8
LD       = sdldstm8
PACKIHX  = packihx
FLASH    = stm8flash

TARGET   = synth

SRC = \
    src/startup.asm \
    src/vectors.asm \
    src/main.asm

OBJ = $(SRC:.asm=.rel)

all: build/$(TARGET).ihx

src/%.rel: src/%.asm
	$(AS) -plosgff -o $@ $<

build/$(TARGET).ihx: $(OBJ)
	$(LD) -nf linker/stm8s103.lk -i build/$(TARGET).ihx $(OBJ)
	$(PACKIHX) build/$(TARGET).ihx > build/$(TARGET).hex

flash: build/$(TARGET).hex
	$(FLASH) -c stlinkv2 -p stm8s103f3 -w $<

clean:
	rm -f src/*.rel src/*.lst src/*.rst src/*.sym
	rm -f build/*
