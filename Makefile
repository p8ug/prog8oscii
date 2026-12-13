#
# Simple Makefile for library demo.
#

# Cross-platform removal command
ifeq ($(OS),Windows_NT)
    CLEAN = del /Q build\* 
    CP = copy
    RM = del /Q
    MD = mkdir
else
    CLEAN = rm -f build/*
    CP = cp -p
    RM = rm -f
    MD = mkdir -p
endif

# disk image settings
DISKTYPE=d64
DISKNAME=oscii
DISK=build/$(DISKNAME).$(DISKTYPE)

# Emulator settings
EMU_CMD=x64sc
EMU_BASE=-default -keymap 1 -model ntsc
EMU_DISK08=-8 $(DISK) -drive8type 1542
EMU_DISK10=-fs10 build -devicebackend10 1 -busdevice10 -trapdevice10
EMU_DISK=$(EMU_DISK08) $(EMU_DISK10)
#EMU_KERNAL=-kernal jiffykernal
EMU_REUSIZE=2048
#EMU_REUSIZE=256
EMU_REU=-reu -reusize $(EMU_REUSIZE) -reuimage build/reu-image.bin -reuimagerw
#EMU_REU=-reu -reusize $(EMU_REUSIZE)
EMU=$(EMU_CMD) $(EMU_BASE) $(EMU_KERNAL) $(EMU_DISK) $(EMU_REU)

PCC=p8c
PCCARGSC64=-srcdirs src -asmlist -target c64 -out build

SRC_FILES	:= $(wildcard src/*.p8 src/c64/*.p8)
PROGS		= build/custchar.prg build/custcharb0.prg build/hello.prg build/tview.prg build/boxes.prg
FONT		= build/oscii.fnt

all: build $(PROGS) $(FONT) disk

build:
	$(MD) build/

build/%.prg: demo/%.p8 $(SRC_FILES) 
	dirs=$$(p8lib srcdirs -target c64 -own) || exit 1; \
        $(PCC) $(PCCARGS) -meminfo -target c64 -srcdirs "$$dirs" -o $@ $<

# the whole character set as a file (tools/mkfont.py), for loading from disk
font: $(FONT)

$(FONT): src/oscii.p8 tools/mkfont.py | build
	python3 tools/mkfont.py src/oscii.p8 $@

# syntax check every demo
check:
	dirs=$$(p8lib srcdirs -target c64 -own) || exit 1; \
	for f in $(PROGS:build/%.prg=demo/%.p8); do $(PCC) -check -target c64 -srcdirs "$$dirs" $$f || exit 1; done

clean:
	$(RM) build/*

disk:	build $(PROGS) $(FONT)
	c1541 -format $(DISKNAME),52 $(DISKTYPE) $(DISK) > /dev/null
	c1541 -attach $(DISK) -write build/custchar.prg custchar,p > /dev/null
	c1541 -attach $(DISK) -write build/custcharb0.prg custcharb0,p > /dev/null
	c1541 -attach $(DISK) -write build/tview.prg tview,p > /dev/null
	c1541 -attach $(DISK) -write build/hello.prg hello,p > /dev/null
	c1541 -attach $(DISK) -write build/boxes.prg boxes,p > /dev/null
	c1541 -attach $(DISK) -write $(FONT) oscii.fnt,p > /dev/null
	c1541 -attach $(DISK) -write demo/testfile.t testfile.t,s > /dev/null

emu:
	$(EMU)

#
# end-of-file
#
