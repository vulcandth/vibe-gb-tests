"""Decode a completed SLOT 01 capture and cross-check its serial transcript."""
from binascii import crc_hqx
from pathlib import Path
import argparse


def decode(serial):
    lines = serial.decode("ascii").splitlines()
    if len(lines) != 7 or lines[0].split()[:2] != ["SLOT", "01"]:
        raise ValueError("expected a SLOT 01 header and six mask lines")
    header = bytes.fromhex(" ".join(lines[0].split()[2:]))
    if len(header) != 4 or header[0] > 1 or any(x >= 16 for x in header[1:]):
        raise ValueError("invalid fault byte or strobe index")
    groups = [bytes.fromhex(line) for line in lines[1:]]
    if any(len(group) != 6 or max(group) >= 32 for group in groups):
        raise ValueError("expected six five-bit masks per line")
    masks = b"".join(groups)
    summary = []
    for scene, start in zip("ABC", (0, 12, 24)):
        block = masks[start:start + 12]
        if header[0] or block[2] & 4:
            selection = "X"
        else:
            selection = "Y" if block[3] & 4 else "N"
        summary.append(f"{scene} {selection} {crc_hqx(block, 0xffff):04X}")
    return bytes([0xa5]) + header + masks, summary


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("serial", type=Path)
    parser.add_argument("--ram", type=Path, help="debugger dump beginning at C200")
    parser.add_argument("--expect-summary", nargs=3, metavar=("A", "B", "C"))
    args = parser.parse_args()
    report, summary = decode(args.serial.read_bytes())
    if args.ram and args.ram.read_bytes()[:len(report)] != report:
        parser.error("C200 completion byte or measurements disagree with serial")
    if args.expect_summary and args.expect_summary != summary:
        parser.error(f"expected {args.expect_summary}, got {summary}")
    if report[1]:
        print("CHECK")
    print(*summary, sep="\n")
