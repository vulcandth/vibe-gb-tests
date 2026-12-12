"""Validate the image that can be sent to the flash programmer."""
import argparse
import hashlib
from pathlib import Path


def check(path, title, cgb_flag=0xc0):
    rom = path.read_bytes()
    if len(rom) != 32768:
        raise ValueError("expected exactly 32 KiB")
    logo = rom[0x104:0x134]
    if hashlib.sha256(logo).hexdigest() != "daf4cabdc852baa0291849203f0b41fd0b4ecd58e0d7aff4a509f5de4d7f9a2e":
        raise ValueError("boot logo mismatch")
    if rom[0x134:0x143].rstrip(b"\0") != title.encode("ascii"):
        raise ValueError("unexpected cartridge title")
    if rom[0x143] != cgb_flag or any(rom[0x147:0x14a]):
        raise ValueError(f"expected CGB flag {cgb_flag:#04x}, ROM-only, 32 KiB, no external RAM")
    if (-sum(rom[0x134:0x14d]) - 25) & 0xff != rom[0x14d]:
        raise ValueError("invalid header checksum")
    if (sum(rom[:0x14e]) + sum(rom[0x150:])) & 0xffff != int.from_bytes(rom[0x14e:0x150], "big"):
        raise ValueError("invalid global checksum")
    print(hashlib.sha256(rom).hexdigest(), path)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("path", type=Path)
    parser.add_argument("title")
    parser.add_argument("--cgb-enhanced", action="store_true")
    args = parser.parse_args()
    check(args.path, args.title, 0x80 if args.cgb_enhanced else 0xc0)
