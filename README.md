# synth

Bare-metal STM8S103F3P6 synth template (sdasstm8, no C runtime).

    make              # build/synth.hex, default app: bytebeat
    make APP=melody   # London Bridge melody with 4 waveforms
    make APP=velvet   # 3 tones + noise + envelopes + patterns (tables: python3 velvet_gen/gen.py)
    make flash    # stm8flash + ST-Link V2
    make clean

Run make from the repository root. Needs SDCC (sdasstm8, sdldstm8, packihx) and stm8flash.
Not yet built or tested on hardware; check hw.inc addresses against RM0016.
