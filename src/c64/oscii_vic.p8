; Showing a character set (oscii.expand()'s, or any other) on the C64: the
; VIC-II's bank, its screen and character pointers, and the screen moved
; with them, for the KERNAL's screen editor (HIBASE) and textio.
;
; The character set and the screen must be in the same 16 KB bank, the
; characters on a 2 KB boundary and the screen on a 1 KB one, and not at
; $1000-$1fff or $9000-$9fff, where the VIC-II sees the character ROM.
; Two usual places:
;   bank 3: the characters at $f800 (the RAM under the KERNAL: expand()
;           can write there) and the screen at $c800 or $cc00
;   bank 2: the characters at $b000 and the screen at $b800 (with BASIC's
;           ROM banked out, as Prog8 programs have it), when $c000-$cfff
;           is taken (overlays have their window there)
; The colours stay at $d800.
;
; textio's setchr(), getchr() and their kind follow the screen (start()
; moves its row table); fill_screen(), clear_screenchars() and the
; scroll routines still write at $0400 (cbm.Screen).  txt.print(),
; chrout() and cls() go through the KERNAL and follow it.
%import textio

oscii_vic {
    %option ignore_unused

    bool active
    ubyte old_bank          ; CIA 2 port A bits 0 and 1
    ubyte old_vmcsb
    ubyte old_hibase

    ; shows the character set at chars, on a screen at screen, with what
    ; was on the screen copied there.  false (and nothing changed) when the
    ; places are not as above, or it was started already.
    sub start(uword chars, uword screen) -> bool {
        if active or (msb(chars) ^ msb(screen)) & $c0 != 0 or chars & $07ff != 0 or screen & $03ff != 0
            return false
        if msb(chars) & $70 == $10      ; $1000-$1fff in bank 0 or 2
            return false
        old_vmcsb = c64.VMCSB
        old_hibase = cbm.HIBASE
        c64.CIA2DDRA |= %00000011
        old_bank = c64.CIA2PRA & %00000011
        sys.memcopy(mkword(old_hibase, 0), screen, 1000)
        show(msb(screen) >> 6 ^ %11, (msb(screen) & $3c) << 2 | (msb(chars) & $38) >> 2, msb(screen))
        active = true
        return true
    }

    ; back to the screen and the character set from before start(): the
    ; screen shows what it had then (start() only copied it), the cursor
    ; stays where it is
    sub stop() {
        if not active
            return
        show(old_bank, old_vmcsb, old_hibase)
        active = false
    }

    ; (start, stop) the VIC-II's bank (CIA 2 port A bits, inverted: %11 is
    ; bank 0), its memory pointers, and the screen's high byte
    sub show(ubyte bank, ubyte vmcsb, ubyte hibase) {
        c64.CIA2PRA = (c64.CIA2PRA & %11111100) | bank
        c64.VMCSB = vmcsb
        move_rows(hibase - cbm.HIBASE)
        cbm.HIBASE = hibase
        ; (the KERNAL makes the cursor's line address from HIBASE when the
        ; cursor is put somewhere: here, where it is)
        txt.plot(txt.get_column(), txt.get_row())
    }

    ; adds delta to the high byte of each of textio's 25 screen row addresses
    asmsub move_rows(ubyte delta @A) clobbers(A, X) {
        %asm {{
            sta  P8ZP_SCRATCH_B1
            ldx  #2*24+1
-           lda  txt.setchr._screenrows,x
            clc
            adc  P8ZP_SCRATCH_B1
            sta  txt.setchr._screenrows,x
            dex
            dex
            bpl  -
            rts
        }}
    }
}
