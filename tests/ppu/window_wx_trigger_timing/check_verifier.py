"""Rebuild the WX pass and failure pictures from the observed shapes and font."""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))
from reference_screen import Screen, check_frames


def screen(page):
    failed = page == "fail"
    if failed:
        page = "wx00"
    frame = Screen()
    if page == "edge":
        frame.box(0, 8, 1, 1)  # WX=8 on the last setup line
        frame.box(0, 81, 8, 15)
        frame.text(104, "EDGE  0E")
    elif page == "wx02":
        frame.box(0, 9, 160, 1)
        frame.box(88, 25, 64, 64)
        frame.text(104, "WX02 3000")
    else:
        frame.box(0, 9, 1, 1)
        frame.box(8, 24, 64, 64)
        frame.text(104, page.upper() + " 3330")
    frame.text(128, "TIME FAIL" if failed else "TIME PASS")
    return frame


if __name__ == "__main__":
    check_frames(HERE / "reference", ("wx00", "wx01", "wx02", "edge", "fail"), screen)
