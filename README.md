# OSCII custom font

This font is based on the [C64 OS custom font](https://www.c64os.com/c64os/usersguide/appendices#charactersets)
which is in VIC-II screen code layout with all glyphs, no control codes.

This font is called OSCII because it is based on the C64 OS font (the 'OS') and ASCII/PETSCII (the 'CII')
and it fills in the empty C64 OS custom character glyphs (119-127, 247-255) with line drawing characters
in normal (lower) and reverse (upper).

It is currently missing custom facing up and facing down tees for the line drawing as I did not want
to overwrite any of the existing glyphs for maximum compatibility with text from C64 OS.

Potentially characters that could be used at 115-116 (reverse: 243-244) which is a somewhat less
useful in text set.  For now though we are sticking to the 9+9 custom characters only.


## Using it

Add the library to your project (`p8lib install`, with `oscii` in your
`p8lib.toml`) and give the compiler its directories, from
`p8lib srcdirs -target c64`.

### `oscii` (`src/oscii.p8`): the font

The font is kept "lite" in the program: the lower half (128 characters,
1 KB) and the few upper characters that are not the reverse of their
lower ones (C64 OS's clock and memory chip, `$e6`, `$ee`, `$ef`).
`oscii.expand(dest)` writes the whole 2 KB character set at `dest`: the
lower half, its reverse as the upper half, then those three.  It reads
only its own copy, so `dest` may be the RAM under the KERNAL (`$f800`).

    oscii.expand($f800)

It has names for the codes a program draws with (screen codes):

| Name | Code | |
|---|---|---|
| `BOX_UL`, `BOX_UR`, `BOX_LL`, `BOX_LR` | `$77`-`$7a` | the corners |
| `BOX_H`, `BOX_V` | `$7b`, `$7c` | the horizontal and vertical lines |
| `BOX_TEE_RIGHT`, `BOX_TEE_LEFT` | `$7d`, `$7e` | the tees facing right and left |
| `BOX_CROSS` | `$7f` | the cross |
| `BOX_TEE_DOWN`, `BOX_TEE_UP` | `$7f` | the cross, for now (above) |
| `CHECK_OFF`, `CHECK_ON` | `$6a`, `$6b` | C64 OS's check boxes |
| `RADIO_OFF`, `RADIO_ON` | `$6c`, `$6d` | C64 OS's radio buttons |
| `CHECK_MARK` | `$71` | C64 OS's check mark |
| `REVERSE` | `$80` | added to a code, its reversed character |

### `oscii_vic` (`src/c64/oscii_vic.p8`, the C64): showing it

`oscii_vic.start(chars, screen)` shows the character set at `chars` on a
screen at `screen`: it sets the VIC-II's bank and pointers, copies what
is on the screen there, and moves the KERNAL's screen editor (`HIBASE`)
and textio's row table with it.  `oscii_vic.stop()` goes back: the old
screen shows what it had before (it was only copied).  Both must be in
one 16 KB bank, the characters on a 2 KB boundary and the screen on a 1
KB one, not at `$1000`-`$1fff` or `$9000`-`$9fff` (the character ROM);
`start()` returns false otherwise.  The usual places:

- bank 3: the characters at `$f800` (under the KERNAL), the screen at
  `$c800`;
- bank 2: the characters at `$b000`, the screen at `$b800`, when
  `$c000`-`$cfff` is taken (a program with overlays has their window
  there).

textio's `setchr()` and `getchr()` follow the screen, and so do
`print()`, `chrout()` and `cls()` (through the KERNAL);
`fill_screen()`, `clear_screenchars()` and the scroll routines still
write at `$0400`.  On the C128 only `oscii` is offered: its VIC-II
pointers are kept in shadow registers, which `oscii_vic` does not know.

    %import oscii
    %import oscii_vic
    ...
    oscii.expand($f800)
    if oscii_vic.start($f800, $c800) {
        txt.setchr(0, 0, oscii.BOX_UL)
        ...
        oscii_vic.stop()
    }

### With uilib

uilib does not need this library, nor this library uilib: the program
joins them.  It builds its theme from the box codes, sets
`CHARSET_OSCII` in its `uilib_features` (the editor's translation then
changes the letters only), and tells uilib where the screen went
(`uilib.SCREEN_RAM`, on the C64):

    uilib.Theme theme_oscii = [oscii.BOX_UL, oscii.BOX_UR, oscii.BOX_LL, oscii.BOX_LR,
                               oscii.BOX_H, oscii.BOX_H, oscii.BOX_V, oscii.BOX_V,
                               oscii.BOX_TEE_DOWN, oscii.BOX_TEE_UP,
                               oscii.BOX_TEE_RIGHT, oscii.BOX_TEE_LEFT, oscii.BOX_CROSS]

### `oscii.fnt`: the font as a file

`make font` writes `build/oscii.fnt`, the whole 2 KB with the load
address `$f800`, made from `src/oscii.p8` by `tools/mkfont.py` (which
expands it as `expand()` does), for a program that loads the font from
disk.  `src/oscii.p8` is the only source of the font.

## Building

`make` builds the demos into `build/` and a disk with them,
`make check` checks them, `make emu` runs VICE with the disk.  `boxes`
shows the box lines, the marks and the ASCII characters, and goes back
to the C64's screen on a key.

## Demos

The `oscii.d64` has some demo files on it.  Your machine (or VICE) might run the
first program (`custchar`) on the disk automatically which will install the font. 
There is also `custcharb0` that uses VIC-II bank 0.

Just loading the font (`custchar` or `custcharb0`) is useful when using JiffyDOS
with the `@T` command to view text files.

The `tview` demo displays a textfile in OSCII format.  Pass the filename on the
`RUN` command line as shown below.

Note that several of these demos assume you are starting from the default C64
screen configuration and attempt to restore it.  So I recommend a reset in between
demos.

```
LOAD"BOXES",8
RUN

LOAD"TVIEW",8
RUN:REM TESTFILE.T

LOAD"CUSTCHAR",8
RUN

LOAD"CUSTCHARB0",8
RUN

LOAD"HELLO",8
RUN
```
