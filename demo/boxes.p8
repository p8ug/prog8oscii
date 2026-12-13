; The OSCII font's box lines and marks (the C64): oscii.expand() writes the
; character set under the KERNAL at $f800, oscii_vic.start() shows it on a
; screen at $c800, a key puts the C64's screen back (oscii_vic.stop()), as it was.
%import oscii
%import oscii_vic
%import textio
%zeropage basicsafe

main {
    sub start() {
        txt.lowercase()
        oscii.expand($f800)
        if not oscii_vic.start($f800, $c800) {
            txt.print("oscii_vic.start() failed\n")
            return
        }
        txt.cls()
        box(2, 2, 20, 9)
        ; a line across with its tees, and one down, crossing it
        ubyte x
        for x in 3 to 22
            txt.setchr(x, 5, oscii.BOX_H)
        txt.setchr(2, 5, oscii.BOX_TEE_RIGHT)
        txt.setchr(23, 5, oscii.BOX_TEE_LEFT)
        ubyte y
        for y in 3 to 11
            txt.setchr(11, y, oscii.BOX_V)
        txt.setchr(11, 2, oscii.BOX_TEE_DOWN)
        txt.setchr(11, 12, oscii.BOX_TEE_UP)
        txt.setchr(11, 5, oscii.BOX_CROSS)
        ; reversed
        box(26, 2, 10, 4)
        reverse(26, 2, 10, 4)
        ; the marks
        txt.setchr(3, 14, oscii.CHECK_OFF)
        txt.setchr(5, 14, oscii.CHECK_ON)
        txt.setchr(7, 14, oscii.RADIO_OFF)
        txt.setchr(9, 14, oscii.RADIO_ON)
        txt.setchr(11, 14, oscii.CHECK_MARK)
        txt.plot(3, 16)
        ; (PETSCII has no `: the ASCII characters at their ASCII codes)
        txt.print("ascii: ")
        txt.print(iso:"\\^_`{|}~")
        txt.print("  press a key")
        void txt.waitkey()
        oscii_vic.stop()
        txt.print("\nback on the c64's screen\n")
    }

    ; a box with its upper left corner at x, y, w by h inside
    sub box(ubyte x, ubyte y, ubyte w, ubyte h) {
        ubyte i
        txt.setchr(x, y, oscii.BOX_UL)
        txt.setchr(x + w + 1, y, oscii.BOX_UR)
        txt.setchr(x, y + h + 1, oscii.BOX_LL)
        txt.setchr(x + w + 1, y + h + 1, oscii.BOX_LR)
        for i in 1 to w {
            txt.setchr(x + i, y, oscii.BOX_H)
            txt.setchr(x + i, y + h + 1, oscii.BOX_H)
        }
        for i in 1 to h {
            txt.setchr(x, y + i, oscii.BOX_V)
            txt.setchr(x + w + 1, y + i, oscii.BOX_V)
        }
    }

    ; reverses the box at x, y (w by h inside) and what is in it
    sub reverse(ubyte x, ubyte y, ubyte w, ubyte h) {
        ubyte i
        ubyte j
        for j in y to y + h + 1 {
            for i in x to x + w + 1
                txt.setchr(i, j, txt.getchr(i, j) | oscii.REVERSE)
        }
    }
}
