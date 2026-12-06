"""Build the survey's original 5-by-7 glyphs as double-size Game Boy tiles."""
import sys
from pathlib import Path

# The index matches the ASCII conversion in src/display.asm.
GLYPHS = {
    " ": "00 00 00 00 00 00 00",
    "0": "0E 11 13 15 19 11 0E", "1": "04 0C 04 04 04 04 0E",
    "2": "0E 11 01 02 04 08 1F", "3": "1E 01 01 0E 01 01 1E",
    "4": "02 06 0A 12 1F 02 02", "5": "1F 10 10 1E 01 01 1E",
    "6": "06 08 10 1E 11 11 0E", "7": "1F 01 02 04 08 08 08",
    "8": "0E 11 11 0E 11 11 0E", "9": "0E 11 11 0F 01 02 0C",
    "A": "0E 11 11 1F 11 11 11", "B": "1E 11 11 1E 11 11 1E",
    "C": "0F 10 10 10 10 10 0F", "D": "1E 11 11 11 11 11 1E",
    "E": "1F 10 10 1E 10 10 1F", "F": "1F 10 10 1E 10 10 10",
    "G": "0F 10 10 13 11 11 0F", "H": "11 11 11 1F 11 11 11",
    "I": "0E 04 04 04 04 04 0E", "J": "07 02 02 02 02 12 0C",
    "K": "11 12 14 18 14 12 11", "L": "10 10 10 10 10 10 1F",
    "M": "11 1B 15 15 11 11 11", "N": "11 19 19 15 13 13 11",
    "O": "0E 11 11 11 11 11 0E", "P": "1E 11 11 1E 10 10 10",
    "Q": "0E 11 11 11 15 12 0D", "R": "1E 11 11 1E 14 12 11",
    "S": "0F 10 10 0E 01 01 1E", "T": "1F 04 04 04 04 04 04",
    "U": "11 11 11 11 11 11 0E", "V": "11 11 11 11 11 0A 04",
    "W": "11 11 11 15 15 1B 11", "X": "11 11 0A 04 0A 11 11",
    "Y": "11 11 0A 04 04 04 04", "Z": "1F 01 02 04 08 10 1F",
}


def tiles():
    data = bytearray()
    for glyph in GLYPHS.values():
        rows = [0]
        for row in bytes.fromhex(glyph):
            bits = "000" + "".join(bit * 2 for bit in f"{row:05b}") + "000"
            rows.extend([int(bits, 2)] * 2)
        rows.append(0)
        for top in (0, 8):
            for shift in (8, 0):
                for row in rows[top:top + 8]:
                    data.extend(((row >> shift) & 255, 0))
    return bytes(data)


if __name__ == "__main__":
    Path(sys.argv[1]).write_bytes(tiles())
