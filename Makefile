# Run from the repository root: make / make flash / make clean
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

all: build/$(TARGET).hex

build:
	mkdir -p build

src/%.rel: src/%.asm src/hw.inc
	$(AS) -plosgff $<

# Objects and the output file are listed inside the .lk file.
build/$(TARGET).ihx: $(OBJ) linker/stm8s103.lk | build
	$(LD) -nf linker/stm8s103.lk

build/$(TARGET).hex: build/$(TARGET).ihx
	$(PACKIHX) $< > $@

flash: build/$(TARGET).hex
	$(FLASH) -c stlinkv2 -p stm8s103f3 -w $<

clean:
	rm -f src/*.rel src/*.lst src/*.rst src/*.sym
	rm -rf build

.PHONY: all flash clean
