"""Verify a hardware-format report and every pixel emitted by an emulator."""
import argparse
from binascii import crc_hqx
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from font import GLYPHS


def check(prefix, expected_page=None, expected_fault=None, model=None, serial=False, measure=False):
    ram = Path(str(prefix) + ".bin").read_bytes()
    pixels = Path(str(prefix) + ".pix").read_bytes()
    if len(ram) < 89 or ram[0] != 0xa5:
        raise ValueError("survey did not complete")
    page, fault = ram[87], ram[1]
    if page > 24 or (expected_page is not None and page != expected_page):
        raise ValueError(f"unexpected page {page}")
    if expected_fault is not None and fault != expected_fault:
        raise ValueError(f"unexpected control flag {fault}")
    curves = [ram[4+i*24:28+i*24] for i in range(3)]
    codes = [f"{crc_hqx(curve, 0xffff):04X}" for curve in curves]
    if bytes.fromhex("".join(codes)) != ram[81:87]:
        raise ValueError("ROM fingerprints disagree with independently calculated CRCs")
    if fault == 0 and not (0 < ram[2] < ram[3] <= 44):
        raise ValueError("unexpected control measurements")

    # Render directly from the 5x7 source, independent of the ROM tilemap,
    # tile atlas layout, assembly character decoding and hexadecimal routines.
    image = bytearray([31]) * (160 * 144)

    def label(x, y, string):
        for char in string:
            for row, bits in enumerate(bytes.fromhex(GLYPHS[char])):
                for col in range(5):
                    if bits & (16 >> col):
                        for dy in range(2):
                            at = (y + 1 + row * 2 + dy) * 160 + x + 3 + col * 2
                            image[at:at+2] = bytes(2)
            x += 16

    title = "DMA 01"
    if measure:
        title = "MEASURE"
    elif model:
        expected_next = "3C53" if model == "CGB" else "AAC4"
        ok = not fault and codes == ["07C8", expected_next, "5659"]
        title = ("PASS " if ok else "FAIL ") + model
    if serial:
        if not model:
            raise ValueError("select a hardware profile with --model")
        serial_title = f"MEASURE {model}" if measure else title
        expected = f"{serial_title} {' '.join(codes)} {fault:02X}\n".encode("ascii")
        if measure:
            for point, values in enumerate(zip(*curves)):
                expected += (" ".join(f"{item:02X}" for item in (point, *values)) + "\n").encode("ascii")
        if Path(str(prefix) + ".serial").read_bytes() != expected:
            raise ValueError(f"serial output differs from {expected!r}")
    if fault:
        for y, string in zip((8, 40, 72, 104), (title if model and not measure else "CHECK", f"FLAG {fault:02X}",
                             f"EMPTY {ram[2]:02X}", f"FULL {ram[3]:02X}")):
            label(8, y, string)
    else:
        label(8, 8, title if page == 0 else f"POINT {page-1:02X}")
        for name, y, code, curve in zip(("SCAN", "NEXT", "TOP"), (40, 72, 104), codes, curves):
            label(8, y, name)
            label(88, y, code if page == 0 else f"{curve[page-1]:02X}")
    if pixels != image:
        raise ValueError(f"LCD mismatch ({len(pixels)} bytes, {sum(a!=b for a,b in zip(pixels,image))} different pixels)")
    return " ".join(codes)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prefix", type=Path)
    parser.add_argument("--page", type=int)
    parser.add_argument("--fault", type=int, default=0)
    parser.add_argument("--model", choices=("CGB", "GBA"), help="select the hardware profile")
    parser.add_argument("--serial", action="store_true", help="also check the complete serial transcript")
    parser.add_argument("--measure", action="store_true", help="validate the measurement cartridge")
    args = parser.parse_args()
    print(check(args.prefix, args.page, args.fault, args.model, args.serial, args.measure))
