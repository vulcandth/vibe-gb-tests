"""Render the verifier text and photographed sprite patterns independently."""
from pathlib import Path
import sys

from reference_screen import Screen, check_frames

# One pair per label. The same pair repeats eight lines below the first.
MASKS = {"L": 0x7E, "D": 0x66, "S": 0x3C, "E": 0xC3, "-": 0}
CASES = {
    "LANE": ("obj_word_update", "106 110 114 118 122", "0D 0D 0D 0D 0D 0D", {
        "lane-cgb": "LL LE LD LE LD LL",
        "lane-gba": "LL LS LD LS LD LL",
    }),
    "SCAN": ("scan_resume", "294 298 302 306 310", "0D 0D 0D 0A 07 07", {
        "scan": "LL LL LL -L -- --",
    }),
    "HOLD": ("vblank_obj_latch", "08 09 0D 10 11", "06 06 16 16 16 06", {
        "hold": "-- -- -- -- -- --",
    }),
    "MAP": ("obj_tile_fetch", "118 122 126 130 134 GAME", "", {
        "map-cgb-a": "LL DD DS DS DD DD DS",
        "map-gba-a": "LL DD SD SS DS DD SS",
        "map-cgb-b": "LL DD DD DD DD DD DD",
        "map-gba-b": "LL DD DD DD DD DD DD",
    }),
}


def markers(frame, x, y, pair):
    for j, mark in enumerate(pair):
        for bit in range(8):
            if MASKS[mark] & (128 >> bit):
                frame.box(x + 8*j + bit, y, 1, 1)


def screen(test, page):
    _, labels, counts, pairs = CASES[test]
    frame = Screen()
    is_map = page.startswith("map-")
    frame.text(0 if is_map else 8, "TIME PASS", x=8 if is_map else 16)
    if is_map:
        frame.text(120, page[-1].upper(), x=0)
    elif page == "hold":
        markers(frame, 1, 0, "L")
    elif page == "scan":
        markers(frame, 0, 19, "-L")
    for i, (label, pair) in enumerate(zip(["CTRL"] + labels.split(), pairs[page].split(), strict=True)):
        if label == "GAME":
            frame.text(120, label, x=88)
            markers(frame, 64, 129, pair)
            continue
        y = (16 if is_map else 32) + 16*i
        frame.text(y, label, x=88 if is_map else 40)
        if not is_map:
            frame.text(y, counts.split()[i], x=120)
        for offset in (4, 12):
            markers(frame, 64 if is_map else 0, y + offset, pair)
    return frame


if __name__ == "__main__":
    test = sys.argv.pop(1)
    folder, _, _, pairs = CASES[test]
    root = Path(__file__).resolve().parents[1] / "tests" / "ppu"
    check_frames(root / ("oam_dma_" + folder) / "reference", pairs, lambda page: screen(test, page))
