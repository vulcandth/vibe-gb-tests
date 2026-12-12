"""Reconstruct the hardware pattern and the SameBoy 1.0.2 failure example."""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))
from reference_screen import Screen, check_frames


def screen(page):
    frame = Screen()
    passed = page == "pass"
    frame.text(8, "TIME PASS" if passed else "TIME FAIL")
    if passed:
        frame.box(83, 1, 5, 1)
    # The lower repeats are separate trials. The counts come from line 1.
    rows = [
        ("OFF", "06", ""),
        ("ONE", "08", "L"),
        ("BOTH", "0B", "LR"),
        ("282", "0B", "LR"),
        ("286", "08", "L") if passed else ("286", "06", ""),
        ("290", "06", ""),
    ]
    for i, (label, count, sides) in enumerate(rows):
        y = 32 + 16*i
        frame.text(y, label)
        frame.text(y, count, x=120)
        for line in (y + 4, y + 12):
            if "L" in sides:
                frame.box(83, line, 5, 1)
            if "R" in sides:
                frame.box(89, line, 6, 1)
    return frame


if __name__ == "__main__":
    check_frames(HERE / "reference", ("pass", "fail"), screen)
