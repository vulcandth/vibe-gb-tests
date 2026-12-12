"""Decode a measurement capture. Optionally compare one page with its standalone ROM."""
import argparse
from pathlib import Path

TITLES = ("LANE", "SCAN", "HOLD")
LABELS = {
    "LANE": ("CTRL", "106", "110", "114", "118", "122"),
    "SCAN": ("CTRL", "294", "298", "302", "306", "310"),
    "HOLD": ("CTRL", "08", "09", "0D", "10", "11"),
}


def read(prefix):
    serial = prefix.with_suffix(".serial").read_bytes()
    ram = prefix.with_suffix(".bin").read_bytes()
    pixels = prefix.with_suffix(".pix").read_bytes()
    lines = serial.splitlines(keepends=True)
    if len(lines) == 3:
        titles = TITLES
    elif len(lines) == 1:
        titles = (lines[0][:4].decode("ascii"),)
    else:
        raise ValueError("expected one standalone report or all three cart reports")
    end = 1 + 7 * len(lines)
    if len(ram) <= end or ram[0] != 0xA5 or ram[end] >= len(lines):
        raise ValueError("incomplete C200 report or unknown page")
    for i, (title, line) in enumerate(zip(titles, lines)):
        data = ram[1 + 7*i:8 + 7*i]
        if title not in TITLES or line != f"{title} 01 {data.hex(' ').upper()}\n".encode():
            raise ValueError(f"serial line {i+1} differs from the RAM report")
        if data[0] or any(not 0 < count < 28 for count in data[1:]):
            raise ValueError(f"{title} has a sweep error. Keep the raw capture.")
    if len(pixels) != 160 * 144 or not set(pixels) <= {0, 31}:
        raise ValueError("expected a 160 × 144 monochrome capture")
    page = ram[end]
    return titles[page], lines[page], pixels


def show(title, line, pixels):
    def marks(y):
        return "".join("#" if p == 0 else "." for p in pixels[160*y:160*y+16])

    print(line.decode(), end="")
    if title == "HOLD":
        print("0D at LY0", marks(0))
        return
    if title == "SCAN":
        print("302 at LY19", marks(19))
    for i, label in enumerate(LABELS[title]):
        print(label, marks(36+16*i), marks(44+16*i))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prefix", type=Path, help="capture path without .bin, .serial or .pix")
    parser.add_argument("--compare", type=Path, help="capture prefix for the same test")
    args = parser.parse_args()
    capture = read(args.prefix)
    show(*capture)
    if args.compare and capture != read(args.compare):
        parser.error("different page, serial report or framebuffer")
