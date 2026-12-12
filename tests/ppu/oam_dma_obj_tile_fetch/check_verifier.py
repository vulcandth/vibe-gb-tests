"""Reconstruct BUS 01 verifier screens from the photographed marker pairs."""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))
from reference_screen import Screen, check_frames

# Left and right sprite on each row, in screen order. See README for photos.
ROWS = ("CTRL", "118", "122", "126", "130", "134", "GAME")
PAIRS = {
    "cgb-a": "LL DD LS LS LD LD LS",
    "cgb-b": "LL -D -S -S -D -D -S",
    "gba-a": "LL DD LD LS LS LD LS",
    "gba-b": "LL DD SD SS DS DD SS",
}
MASKS = {"L": 0x7e, "S": 0x3c, "D": 0x66, "-": 0}


def screen(page):
    frame = Screen()
    frame.text(0, "TIME PASS")
    frame.text(120, page[-1].upper(), x=0)
    x = 16 if page.endswith("-a") else 64
    for i, (label, pair) in enumerate(zip(ROWS, PAIRS[page].split(), strict=True)):
        game = label == "GAME"
        frame.text(120 if game else 16 + i*16, label, x=88)
        for y in ((129,) if game else (20 + i*16, 28 + i*16)):
            for j, mark in enumerate(pair):
                for bit in range(8):
                    if MASKS[mark] & (128 >> bit):
                        frame.box(x + j*8 + bit, y, 1, 1)
    return frame


if __name__ == "__main__":
    check_frames(HERE / "reference", PAIRS, screen)
