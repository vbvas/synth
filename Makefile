# Run from the repository root.
#   make                 build the default app (bytebeat)
#   make APP=melody      build src/melody.asm instead
#   make flash [APP=..]  flash with stm8flash + ST-Link V2
#   make clean
AS       = sdasstm8
LD       = sdldstm8
PACKIHX  = packihx
FLASH    = stm8flash

TARGET   = synth
APP     ?= bytebeat

OBJ = src/startup.rel src/vectors.rel build/app.rel

all: build/$(TARGET).hex

build:
	mkdir -p build

# The app source is copied to build/app.asm; linker/stm8s103.lk lists build/app.rel.
build/app.asm: FORCE | build
	@test -f src/$(APP).asm || { echo "no src/$(APP).asm"; exit 1; }
	@cmp -s src/$(APP).asm $@ || cp src/$(APP).asm $@

build/app.rel: build/app.asm src/hw.inc
	$(AS) -plosgff $<

src/%.rel: src/%.asm src/hw.inc
	$(AS) -plosgff $<

build/$(TARGET).ihx: $(OBJ) linker/stm8s103.lk | build
	$(LD) -nf linker/stm8s103.lk

build/$(TARGET).hex: build/$(TARGET).ihx
	$(PACKIHX) $< > $@

flash: build/$(TARGET).hex
	$(FLASH) -c stlinkv2 -p stm8s103f3 -w $<

clean:
	rm -f src/*.rel src/*.lst src/*.rst src/*.sym
	rm -rf build

FORCE:
.PHONY: all flash clean FORCE
