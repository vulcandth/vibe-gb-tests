"""Recompute the CGB C summary from the 24 transcribed hardware photographs."""
from binascii import crc_hqx
from csv import DictReader
from pathlib import Path

with (Path(__file__).parent / "reference/cgb-c-hardware.tsv").open() as source:
    rows = list(DictReader(source, delimiter="\t"))
if [int(row["point_hex"], 16) for row in rows] != list(range(24)):
    raise ValueError("expected photographed points 00 through 17 in launch order")
for field, expected in (("scan_hex", 0x07C8), ("next_hex", 0x3C53), ("top_hex", 0x5659)):
    actual = crc_hqx(bytes(int(row[field], 16) for row in rows), 0xffff)
    if actual != expected:
        raise ValueError(f"{field}: photographed summary {expected:04X}, computed {actual:04X}")
