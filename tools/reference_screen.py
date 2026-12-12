"""Draw and check monochrome Game Boy reference frames using the ROM font."""
import argparse
from struct import pack
import zlib

from font import GLYPHS


class Screen:
    def __init__(self):
        self.pixels = bytearray([255]) * (160 * 144)

    def box(self, x, y, width, height):
        for row in range(y, y + height):
            start = row * 160 + x
            self.pixels[start:start + width] = bytes(width)

    def text(self, y, label, x=8):
        for i, char in enumerate(label):
            for j, bits in enumerate(bytes.fromhex(GLYPHS[char])):
                for k in range(5):
                    if bits & (16 >> k):
                        self.box(x + 3 + 16*i + 2*k, y + 1 + 2*j, 2, 2)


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


def check_frames(directory, pages, render):
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true", help="regenerate reference PNGs")
    args = parser.parse_args()
    for page in pages:
        path = directory / f"verify-{page}.png"
        pixels = render(page).pixels
        if args.write:
            path.write_bytes(png(pixels))
            continue
        actual = path.read_bytes()
        if actual != png(pixels, actual):
            raise ValueError(f"{path} disagrees with the reference renderer")
