#!/usr/bin/env python3
"""Make oscii.fnt, the whole OSCII character set as a file: 2 KB as a PRG
file with load address $f800 (or -load ADDR), for a program that loads it
from disk.

    python3 tools/mkfont.py [-load ADDR] FONT OUT

FONT is src/oscii.p8: its LOWER bytes (the lower half, 1 KB) are expanded
as oscii.expand() does: the upper half is their reverse, then each line of
EXCEPTIONS (a screen code and its 8 bytes) replaces that character.

FONT may also be a whole character set: `.byte` lines without those labels
(the first 2048 bytes are used), or a binary file of 2048 bytes, or 2050
with a load address in front (a .64c file).
"""
import re
import sys

SIZE = 2048
LOAD = 0xf800


def parse_bytes(text):
    """The .byte values of the text, by label (None before the first)."""
    sections = {}
    label = None
    for line in text.splitlines():
        m = re.match(r'\s*(\w+):\s*$', line)
        if m:
            label = m.group(1)
            continue
        m = re.match(r'\s*(?:\w+\s+)?\.byte\s+(.*?)\s*(;.*)?$', line)
        if not m:
            continue
        row = []
        for v in m.group(1).split(','):
            v = v.strip()
            row.append(int(v[1:], 16) if v.startswith('$') else
                       int(v[1:], 2) if v.startswith('%') else int(v))
        sections.setdefault(label, []).append(row)
    return sections


def expand(lower, exceptions):
    font = bytearray(lower) + bytearray(b ^ 0xff for b in lower)
    for row in exceptions:
        if len(row) != 9:
            sys.exit(f'EXCEPTIONS: a screen code and 8 bytes, not {row}')
        font[row[0] * 8:row[0] * 8 + 8] = bytes(row[1:])
    return bytes(font)


def read_font(path):
    data = open(path, 'rb').read()
    if len(data) in (SIZE, SIZE + 2) and not data[:SIZE].isascii():
        return data[-SIZE:]
    sections = parse_bytes(data.decode(errors='replace'))
    if 'LOWER' in sections:
        lower = [b for row in sections['LOWER'] for b in row]
        if len(lower) != SIZE // 2:
            sys.exit(f'{path}: LOWER has {len(lower)} bytes, not {SIZE // 2}')
        return expand(lower, sections.get('EXCEPTIONS', []))
    out = [b for rows in sections.values() for row in rows for b in row]
    if len(out) < SIZE:
        sys.exit(f'{path}: {len(out)} bytes of font, need {SIZE}')
    return bytes(out[:SIZE])


def main():
    args = sys.argv[1:]
    load = LOAD
    if len(args) == 4 and args[0] == '-load':
        load = int(args[1][1:], 16) if args[1].startswith('$') else int(args[1], 0)
        args = args[2:]
    if len(args) != 2:
        sys.exit(__doc__)
    font = read_font(args[0])
    with open(args[1], 'wb') as f:
        f.write(bytes([load & 0xff, load >> 8]) + font)


if __name__ == '__main__':
    main()
