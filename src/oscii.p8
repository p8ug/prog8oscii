; OSCII (C64 OS + ASCII): the C64 OS character set (the C64's lowercase set
; with the ASCII characters PETSCII lacks: \ ^ _ ` { | } ~), with box lines
; in its 9 blank custom characters ($77-$7f, reversed $f7-$ff).
;
; The font is kept "lite": the lower half (128 characters, 1 KB) and the
; few upper characters that are not the reverse of their lower ones.
; expand() makes the whole 2 KB character set from them, wherever the
; program puts it.  oscii.fnt (make font, tools/mkfont.py) is the whole
; set as a file, for a program that loads it from disk.
;
; No licence restrictions:
; C64 OS Discord developer channel discussion (not private DM):
; gillham — 2/13/26, 3:46 PM
; How do you feel about people using the C64 OS custom character set outside of C64 OS?
; ...
; Greg Nacu — 2/13/26, 3:51 PM
; I don't think I have any particular claim on it. It's just ASCII glyphs subbed into the standard PETSCII encoding.
; The details of how I convert are here: https://www.c64os.com/post/petsciiasciiconversion
;

oscii {
    %option ignore_unused

    ; the character set's size, for expand()
    const uword SIZE = 2048
    ; add to a screen code for its reversed character
    const ubyte REVERSE = $80

    ; the box lines (screen codes): the tees facing down and up are the
    ; cross for now (no C64 OS glyph is given up for them)
    const ubyte BOX_UL = $77            ; upper left corner
    const ubyte BOX_UR = $78            ; upper right corner
    const ubyte BOX_LL = $79            ; lower left corner
    const ubyte BOX_LR = $7a            ; lower right corner
    const ubyte BOX_H = $7b             ; horizontal line
    const ubyte BOX_V = $7c             ; vertical line
    const ubyte BOX_TEE_RIGHT = $7d     ; tee facing right
    const ubyte BOX_TEE_LEFT = $7e      ; tee facing left
    const ubyte BOX_CROSS = $7f         ; cross
    const ubyte BOX_TEE_DOWN = BOX_CROSS
    const ubyte BOX_TEE_UP = BOX_CROSS

    ; C64 OS's check boxes and radio buttons (off, on) and check mark
    const ubyte CHECK_OFF = $6a
    const ubyte CHECK_ON = $6b
    const ubyte RADIO_OFF = $6c
    const ubyte RADIO_ON = $6d
    const ubyte CHECK_MARK = $71

    ; writes the whole character set (SIZE bytes) at dest: the lower half,
    ; its reverse as the upper half, then the upper characters of their
    ; own.  It reads only its own data, so dest may be RAM under a ROM
    ; (the C64's KERNAL at $e000), not under the I/O chips ($d000).
    sub expand(uword dest) {
        sys.memcopy(&LOWER, dest, SIZE / 2)
        uword src = &LOWER
        uword dst = dest + SIZE / 2
        repeat SIZE / 2 {
            @(dst) = ~@(src)
            src++
            dst++
        }
        ; EXCEPTIONS: a screen code and its 8 bytes, each
        uword p = &EXCEPTIONS
        repeat EXCEPTIONS_COUNT {
            sys.memcopy(p + 1, dest + (@(p) as uword) * 8, 8)
            p += 9
        }
    }

    ; the lower half: the C64 OS characters $00-$7f, box lines at $77-$7f
LOWER:
        %asm {{
	.byte	$00, $3C, $66, $6E, $6E, $60, $3C, $00
	.byte	$00, $00, $3C, $06, $3E, $66, $3E, $00
	.byte	$00, $60, $6C, $76, $66, $66, $7C, $00
	.byte	$00, $00, $3E, $60, $60, $60, $3E, $00
	.byte	$00, $06, $36, $6E, $66, $66, $3E, $00
	.byte	$00, $00, $3C, $66, $7E, $60, $3C, $00
	.byte	$00, $1E, $30, $3C, $30, $30, $30, $00
	.byte	$00, $00, $3E, $66, $66, $3E, $06, $3C
	.byte	$00, $60, $6C, $76, $66, $66, $66, $00
	.byte	$18, $00, $78, $18, $18, $18, $7E, $00
	.byte	$0C, $00, $3C, $0C, $0C, $0C, $6C, $38
	.byte	$00, $60, $66, $6C, $78, $6C, $66, $00
	.byte	$00, $38, $18, $18, $18, $18, $3C, $00
	.byte	$00, $00, $7E, $6B, $6B, $6B, $6B, $00
	.byte	$00, $00, $7C, $66, $66, $66, $66, $00
	.byte	$00, $00, $3C, $66, $66, $66, $3C, $00
	.byte	$00, $00, $7C, $66, $66, $66, $7C, $60
	.byte	$00, $00, $3E, $66, $66, $6E, $36, $06
	.byte	$00, $00, $76, $38, $30, $30, $78, $00
	.byte	$00, $00, $3C, $60, $7E, $06, $7C, $00
	.byte	$00, $30, $3C, $30, $30, $30, $1C, $00
	.byte	$00, $00, $66, $66, $66, $66, $3C, $00
	.byte	$00, $00, $66, $66, $66, $3C, $18, $00
	.byte	$00, $00, $63, $6B, $6B, $7F, $36, $00
	.byte	$00, $00, $66, $3C, $18, $3C, $66, $00
	.byte	$00, $00, $66, $66, $66, $3E, $06, $3C
	.byte	$00, $00, $7E, $0C, $18, $30, $7E, $00
	.byte	$00, $38, $20, $20, $20, $20, $38, $00
	.byte	$00, $60, $30, $18, $0C, $06, $03, $00
	.byte	$00, $1C, $04, $04, $04, $04, $1C, $00
	.byte	$00, $18, $3C, $66, $00, $00, $00, $00
	.byte	$00, $00, $00, $00, $00, $00, $FF, $00
	.byte	$00, $00, $00, $00, $00, $00, $00, $00
	.byte	$00, $18, $18, $18, $18, $00, $18, $00
	.byte	$00, $36, $36, $24, $00, $00, $00, $00
	.byte	$00, $00, $36, $7F, $36, $7F, $36, $00
	.byte	$00, $18, $1C, $30, $3C, $0C, $38, $18
	.byte	$00, $73, $56, $6C, $1B, $35, $67, $00
	.byte	$00, $38, $6C, $38, $6E, $6C, $3E, $00
	.byte	$00, $18, $18, $10, $00, $00, $00, $00
	.byte	$00, $18, $30, $30, $30, $30, $18, $00
	.byte	$00, $18, $0C, $0C, $0C, $0C, $18, $00
	.byte	$00, $00, $66, $3C, $FF, $3C, $66, $00
	.byte	$00, $00, $18, $18, $7E, $18, $18, $00
	.byte	$00, $00, $00, $00, $00, $18, $18, $30
	.byte	$00, $00, $00, $00, $7E, $00, $00, $00
	.byte	$00, $00, $00, $00, $00, $18, $18, $00
	.byte	$00, $0C, $0C, $18, $18, $30, $30, $00
	.byte	$00, $3C, $66, $6E, $76, $66, $3C, $00
	.byte	$00, $18, $38, $18, $18, $18, $7E, $00
	.byte	$00, $78, $0C, $0C, $18, $30, $7E, $00
	.byte	$00, $7E, $0C, $1C, $06, $06, $7C, $00
	.byte	$00, $0C, $18, $36, $66, $7E, $06, $00
	.byte	$00, $7C, $60, $7C, $06, $06, $7C, $00
	.byte	$00, $3C, $60, $7C, $66, $66, $3C, $00
	.byte	$00, $7E, $06, $0C, $0C, $18, $18, $00
	.byte	$00, $3C, $66, $3C, $66, $66, $3C, $00
	.byte	$00, $3C, $66, $66, $3E, $06, $3C, $00
	.byte	$00, $00, $18, $18, $00, $18, $18, $00
	.byte	$00, $00, $18, $18, $00, $18, $18, $30
	.byte	$00, $00, $0C, $18, $30, $18, $0C, $00
	.byte	$00, $00, $00, $7E, $00, $7E, $00, $00
	.byte	$00, $00, $30, $18, $0C, $18, $30, $00
	.byte	$00, $3C, $66, $0E, $1C, $00, $18, $00
	.byte	$60, $30, $18, $00, $00, $00, $00, $00
	.byte	$00, $3C, $66, $66, $7E, $66, $66, $00
	.byte	$00, $7C, $66, $7C, $66, $66, $7C, $00
	.byte	$00, $3E, $60, $60, $60, $60, $3E, $00
	.byte	$00, $7C, $66, $66, $66, $66, $7C, $00
	.byte	$00, $7E, $60, $7C, $60, $60, $7E, $00
	.byte	$00, $7E, $60, $7C, $60, $60, $60, $00
	.byte	$00, $3E, $60, $6E, $66, $66, $3E, $00
	.byte	$00, $66, $66, $7E, $66, $66, $66, $00
	.byte	$00, $3C, $18, $18, $18, $18, $3C, $00
	.byte	$00, $1C, $0C, $0C, $0C, $6C, $38, $00
	.byte	$00, $66, $6C, $78, $78, $6C, $66, $00
	.byte	$00, $60, $60, $60, $60, $60, $7E, $00
	.byte	$00, $63, $77, $7F, $6B, $63, $63, $00
	.byte	$00, $66, $76, $7E, $6E, $66, $66, $00
	.byte	$00, $3C, $66, $66, $66, $66, $3C, $00
	.byte	$00, $7C, $66, $66, $7C, $60, $60, $00
	.byte	$00, $3C, $66, $66, $66, $6C, $3E, $00
	.byte	$00, $7C, $66, $66, $7C, $66, $66, $00
	.byte	$00, $3C, $60, $78, $1E, $06, $7C, $00
	.byte	$00, $7E, $18, $18, $18, $18, $18, $00
	.byte	$00, $66, $66, $66, $66, $66, $3C, $00
	.byte	$00, $66, $66, $66, $66, $3C, $18, $00
	.byte	$00, $63, $63, $6B, $6B, $7F, $36, $00
	.byte	$00, $66, $66, $3C, $3C, $66, $66, $00
	.byte	$00, $66, $66, $3C, $18, $18, $18, $00
	.byte	$00, $7E, $0C, $18, $30, $60, $7E, $00
	.byte	$00, $1C, $10, $60, $10, $10, $1C, $00
	.byte	$08, $08, $08, $08, $08, $08, $08, $08
	.byte	$00, $38, $08, $06, $08, $08, $38, $00
	.byte	$00, $32, $7A, $5E, $4C, $00, $00, $00
	.byte	$88, $44, $22, $11, $88, $44, $22, $11
	.byte	$00, $00, $00, $00, $00, $00, $00, $00
	.byte	$00, $38, $67, $66, $66, $67, $38, $00
	.byte	$00, $00, $18, $3C, $7E, $66, $00, $00
	.byte	$00, $00, $66, $7E, $3C, $18, $00, $00
	.byte	$00, $0C, $1C, $38, $38, $1C, $0C, $00
	.byte	$00, $30, $38, $1C, $1C, $38, $30, $00
	.byte	$3E, $41, $49, $49, $45, $41, $3E, $00
	.byte	$08, $3C, $49, $41, $11, $3E, $10, $00
	.byte	$00, $00, $00, $00, $00, $DB, $DB, $00
	.byte	$88, $44, $22, $11, $88, $44, $22, $11
	.byte	$3E, $41, $41, $41, $41, $41, $3E, $00
	.byte	$3E, $41, $43, $66, $7D, $59, $3E, $00
	.byte	$00, $1C, $22, $41, $41, $22, $1C, $00
	.byte	$00, $1C, $22, $5D, $5D, $22, $1C, $00
	.byte	$FF, $81, $BD, $B9, $B1, $A1, $81, $FF
	.byte	$FF, $00, $FF, $00, $FF, $00, $FF, $FF
	.byte	$1C, $22, $5D, $51, $5D, $22, $1C, $00
	.byte	$00, $01, $03, $06, $6C, $38, $10, $00
	.byte	$00, $7E, $00, $7E, $00, $7E, $00, $00
	.byte	$00, $00, $00, $FF, $08, $00, $00, $00
	.byte	$00, $1C, $14, $D5, $14, $1C, $08, $00
	.byte	$54, $A0, $40, $80, $40, $80, $40, $80
	.byte	$00, $2A, $2A, $2A, $2A, $2A, $2A, $00
	.byte	$00, $00, $00, $1F, $1F, $18, $18, $18	; $77 box: upper left corner
	.byte	$00, $00, $00, $F8, $F8, $18, $18, $18	; $78 box: upper right corner
	.byte	$18, $18, $18, $1F, $1F, $00, $00, $00	; $79 box: lower left corner
	.byte	$18, $18, $18, $F8, $F8, $00, $00, $00	; $7a box: lower right corner
	.byte	$00, $00, $00, $FF, $FF, $00, $00, $00	; $7b box: horizontal line
	.byte	$18, $18, $18, $18, $18, $18, $18, $18	; $7c box: vertical line
	.byte	$18, $18, $18, $1F, $1F, $18, $18, $18	; $7d box: tee facing right
	.byte	$18, $18, $18, $F8, $F8, $18, $18, $18	; $7e box: tee facing left
	.byte	$18, $18, $18, $FF, $FF, $18, $18, $18	; $7f box: cross
        }}

    ; the upper characters that are not the reverse of their lower ones
    const ubyte EXCEPTIONS_COUNT = 3
EXCEPTIONS:
        %asm {{
	.byte	$E6,  $C1, $BE, $BE, $B6, $BA, $BE, $C1, $FF	; the clock
	.byte	$EE,  $EB, $D1, $A0, $C1, $82, $C5, $EB, $FF	; the memory chip (left half)
	.byte	$EF,  $FF, $F7, $EB, $DD, $88, $EB, $E3, $FF	; the memory chip (right half)
        }}
}
