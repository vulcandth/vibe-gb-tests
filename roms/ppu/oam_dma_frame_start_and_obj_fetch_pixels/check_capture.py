"""Check a completed debugger capture against the outgoing serial stream."""
import argparse
from binascii import crc_hqx
from pathlib import Path


def check(prefix, model, page):
    ram = prefix.with_suffix(".bin").read_bytes()
    if len(ram) < 43 or ram[0] != 0xA5:
        raise ValueError("incomplete C300 report")
    fault, empty, loaded = ram[1:4]
    if fault or not (0 < empty < loaded <= 44):
        raise ValueError(f"invalid timing controls {ram[1:4].hex()}")
    curves = [ram[4:20], ram[20:36]]
    codes = [crc_hqx(curve, 0xFFFF) for curve in curves]
    if ram[36:40] != b"".join(code.to_bytes(2, "big") for code in codes):
        raise ValueError("row CRCs disagree with raw readings")
    lines = [f"EDGE 01 {model} {codes[0]:04X} {codes[1]:04X} {empty:02X}{loaded:02X} {fault:02X}"]
    for phase, (row0, row1) in enumerate(zip(*curves)):
        lines.append(f"{phase:02X} {row0:02X} {row1:02X}")
    if prefix.with_suffix(".serial").read_bytes() != ("\n".join(lines) + "\n").encode("ascii"):
        raise ValueError("outgoing link bytes disagree with WRAM")
    if ram[40] != page:
        raise ValueError(f"expected page {page}, got {ram[40]}")
    pixels = prefix.with_suffix(".pix").read_bytes()
    if len(pixels) != 160 * 144 or not set(pixels) <= {0, 31}:
        raise ValueError("expected 160 by 144 monochrome pixels, red intensity 0 or 31")
    if page == 4:
        expected = bytearray([31] * 160)
        for x in range(8, 135, 14):
            expected[x:x+8] = bytes(8)
        for y in range(40, 112, 6):
            if pixels[160*y:160*(y+1)] != expected:
                raise ValueError(f"missing or displaced control sprite on row {y}")
    return lines[0]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prefix", type=Path)
    parser.add_argument("model", choices=["CGB", "GBA"])
    parser.add_argument("page", type=int, choices=range(5))
    args = parser.parse_args()
    print(check(args.prefix, args.model, args.page))
