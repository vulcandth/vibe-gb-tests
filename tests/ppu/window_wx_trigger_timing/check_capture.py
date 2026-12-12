"""Check a WX01 transcript and optionally decode a raw 160x144 SameBoy capture."""
import argparse
from pathlib import Path


CASES = [(8, 7, 23), (8, 8, 23), (167, 167, 23)]
CASES += [(8, 7, t) for t in (21, 22, 24, 25)]
CASES += [(old, new, t) for old, new in ((9, 7), (7, 8)) for t in range(21, 26)]


def decode(data):
    lines = data.decode("ascii").split("\n")
    if len(lines) != len(CASES) + 3 or lines[0] != "WX01" or lines[-2:] != ["END", ""]:
        raise ValueError("expected WX01, 17 cases and END with LF terminators")
    report = bytearray([0xa5])
    for i, (old, new, t) in enumerate(CASES):
        prefix = f"{i:02X} {old:02X} {new:02X} {t:02X} "
        line = lines[i + 1]
        modes = line[len(prefix):]
        if not line.startswith(prefix) or len(modes) != 4 or not set(modes) <= set("0123"):
            raise ValueError(f"malformed or misplaced case {i:02X}: {line!r}")
        report.extend(map(int, modes))
    return report


def describe(pixels, edge=False):
    if len(pixels) != 160 * 144 or not set(pixels) <= {0, 31}:
        raise ValueError("expected a monochrome .pix file with 5-bit shades")

    def dark(x, y, w, h):
        return sum(pixels[row*160+x:row*160+x+w].count(0) for row in range(y, y+h))

    if edge:
        return f"edge={dark(0, 9, 8, 64)}/512 ruler={dark(0, 81, 8, 15)}/120"
    # Exclude the top/bottom row so both marker phases have equal area.
    left, right = (dark(x, 25, 64, 63) for x in (8, 88))
    side = {(4032, 0): "left", (0, 4032): "right"}.get((left, right), "inspect")
    return f"marker={side} black pixels on LY9={dark(0, 9, 160, 1)}"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("serial", type=Path)
    parser.add_argument("--ram", type=Path, help="binary dump beginning at C200")
    parser.add_argument("--pixels", type=Path, help="tools/run_sameboy.c .pix file")
    parser.add_argument("--edge", action="store_true", help="decode the Down view")
    args = parser.parse_args()
    report = decode(args.serial.read_bytes())
    if args.ram and args.ram.read_bytes()[:len(report)] != report:
        parser.error("completion byte or STAT samples disagree with serial")
    print(f"WX01: {len(CASES)} cases, {len(report)-1} STAT samples")
    if args.pixels:
        print(describe(args.pixels.read_bytes(), args.edge))
