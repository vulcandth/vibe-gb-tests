"""Read BUS, MAP and TAG serial, RAM and pixels from tools/run_sameboy.c."""
import argparse
from pathlib import Path

LABELS = ("CTRL", "118", "122", "126", "130", "134", "GAME")
MARKS = {0x7e: "long", 0x3c: "short", 0x66: "split", 0: "blank",
         0x81: "end dots", 0xc3: "end pairs", 0xff: "solid", 0x18: "center pair"}


def decode(prefix):
    ram = prefix.with_suffix(".bin").read_bytes()
    if len(ram) < 7 or ram[0] != 0xa5 or ram[6] > 1:
        raise ValueError("incomplete C200 report or unknown page")
    serial = prefix.with_suffix(".serial").read_bytes()
    tag = serial[:7].decode("ascii")
    if tag not in ("BUS 01 ", "MAP 01 ", "TAG 01 "):
        raise ValueError("unknown measurement")
    source = tag != "BUS 01 "
    line = tag + ram[1:6].hex(" ").upper() + "\n"
    if serial != line.encode("ascii"):
        raise ValueError("serial line differs from the RAM report")
    print(line, end="")
    pixels = prefix.with_suffix(".pix").read_bytes()
    if len(pixels) != 160 * 144 or not set(pixels) <= {0, 31}:
        raise ValueError("expected 160 × 144 monochrome pixels in 5-bit shades")
    x = 64 if source or ram[6] else 16
    print("Page", "AB"[ram[6]])

    def pair(y):
        result = []
        for left in (x, x + 8):
            start = y * 160 + left
            bits = sum(128 >> i for i, p in enumerate(pixels[start:start + 8]) if p == 0)
            result.append(MARKS.get(bits, f"0x{bits:02X}"))
        return "/".join(result)

    for i, label in enumerate(LABELS):
        lines = (129,) if label == "GAME" else (20 + 16*i, 28 + 16*i)
        print(label, *(pair(y) for y in lines))
    if ram[1] or any(n == 0 or n >= 16 for n in ram[2:6]):
        raise ValueError("invalid timing sweep, keep the capture for diagnosis")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prefix", type=Path, help="path without .serial, .bin or .pix")
    decode(parser.parse_args().prefix)
