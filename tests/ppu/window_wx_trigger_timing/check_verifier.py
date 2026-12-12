"""Rebuild the WX pass and failure pictures from the observed shapes and font."""
import argparse
from pathlib import Path
from struct import pack
import sys
import zlib

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))
from font import GLYPHS


def screen(page):
    failed = page == "fail"
    if failed:
        page = "wx00"
    pixels = bytearray([255]) * (160 * 144)

    def box(x, y, width, height):
        for row in range(y, y + height):
            start = row * 160 + x
            pixels[start:start + width] = bytes(width)

    def text(y, label):
        for i, char in enumerate(label):
            for j, bits in enumerate(bytes.fromhex(GLYPHS[char])):
                for k in range(5):
                    if bits & (16 >> k):
                        box(11 + 16*i + 2*k, y + 1 + 2*j, 2, 2)

    if page == "edge":
        box(0, 8, 1, 1)  # WX=8 on the last setup line
        box(0, 81, 8, 15)
        text(104, "EDGE  0E")
    elif page == "wx02":
        box(0, 9, 160, 1)
        box(88, 25, 64, 64)
        text(104, "WX02 3000")
    else:
        box(0, 9, 1, 1)
        box(8, 24, 64, 64)
        text(104, page.upper() + " 3330")
    text(128, "TIME FAIL" if failed else "TIME PASS")
    return pixels


def png(pixels, stored=None):
    def chunk(kind, data):
        return pack(">I", len(data)) + kind + data + pack(">I", zlib.crc32(kind + data))

    rows = b"".join(b"\x00" + pixels[i:i + 160] for i in range(0, len(pixels), 160))
    # Our PNGs have a single IDAT chunk after IHDR. Different zlib versions
    # can encode the same rows differently. Validate the rows and chunk CRC.
    payload = zlib.compress(rows, 9) if stored is None else stored[41:-16]
    if zlib.decompress(payload) != rows:
        raise ValueError("unexpected pixel data")
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", pack(">IIBBBBB", 160, 144, 8, 0, 0, 0, 0))
            + chunk(b"IDAT", payload) + chunk(b"IEND", b""))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="regenerate reference PNGs")
    args = parser.parse_args()
    for page in ("wx00", "wx01", "wx02", "edge", "fail"):
        path = HERE / "reference" / f"verify-{page}.png"
        if args.write:
            path.write_bytes(png(screen(page)))
            continue
        actual = path.read_bytes()
        if actual != png(screen(page), actual):
            raise ValueError(f"{path} disagrees with the reference renderer")
