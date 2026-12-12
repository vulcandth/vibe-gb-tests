# Window trigger timing

The window is a second tile map that can cover the background. WX sets its left edge. What happens if the CPU moves that edge by one pixel just as the PPU starts drawing?

**WX00** moves the window left (8 → 7). If the PPU counts that line, the block stays on the left like the WX01 control. Skipping a line moves it to the right like WX02. **EDGE 0E** moves the window right (7 → 8) on 64 consecutive lines. A missed start leaves a long black bar.

## Verification

Expect `PASS TIME WX` over serial and **TIME PASS** on every page. Then check all four pictures in order. A timing pass alone cannot tell you which pixels the PPU drew.

| At boot | Right | Right again | Down |
| --- | --- | --- | --- |
| ![WX00 left](reference/verify-wx00.png) | ![WX01 left](reference/verify-wx01.png) | ![WX02 right](reference/verify-wx02.png) | ![EDGE short bar](reference/verify-edge.png) |
| Left block | Left block | Right block, line across the top | Short bar only, above the text |

The verifier compares twelve STAT samples, four for each ordinary page. A mismatch sends `FAIL TIME WX` and displays [TIME FAIL](reference/verify-fail.png). The serial line ends in LF. Wait for C200=A5 and two full frames, then hold and release each direction for three frames each. C201–C20C hold the samples in page order. C212 holds 0 for pass or 1 for fail. Up returns to WX00.

## Console results

The MBC3000 ran the v1 **measurement** ROM (SHA-256 `01d7a51ea40d80f66ac3d0f1874742619a2e079338d235252955d86c77834360`). All four consoles showed the following values. Each set of four photos was taken in the order below.

| Page | Bottom line | Modes | Picture |
| --- | --- | --- | --- |
| WX00 | 08 07 T17 | 3330 | Left block |
| EDGE 0E | 07 08 T17 | — | Short bar only |
| WX01 | 08 08 T17 | 3330 | Left block |
| WX02 | A7 A7 T17 | 3000 | Right block, black line across the screen |

Photo numbers are 1000009661–64 (GBA), 1000009665–68 (CGB B), 1000009670–73 (CGB C) and 1000009674–77 (blue CGB, identified as D in the earlier tests). The photos establish the digits and shapes. The [reference renderer](check_verifier.py) reconstructs the exact pixels from the tile layout and font, including a one-pixel mark at the left edge of the setup line. The photographs cannot resolve every pixel. We have no console transcript for the full sweep or separate photo of the single-line WX0E case.

## Measurement

Record WX00, press Down for EDGE 0E, then Up and Right twice for WX01 and WX02. Include the left edge and top of the display. Left and Right cycle through all 17 cases. If the short bar is missing, check that the edge is visible.

## Reading the display

In `WX00 3330`, 00 is the case number. The four digits are STAT modes from four frames in the startup sweep. Each 3 means pixel transfer and each 0 means HBlank. The bottom line gives old WX, new WX and nominal write time in hexadecimal. For example, `08 07 T17` changes WX from 8 to 7 at slot 23 decimal. Each ordinary page continuously repeats one write on LY 9.

A white window covers a black background stripe on LY 9. Uncovered pixels remain black. Lower down, alternate window tile rows have opposite black/white patterns in the two tile addressing modes. Switching LCDC bit 4 during each HBlank makes one 64×64 block solid. A left block matches the row parity of the on-screen control. A right block matches one skipped row. Parity alone cannot distinguish every possible counter change.

**EDGE 0E** is an additional view of the reverse write. It repeats the same slot on LY 9–72, resetting WX to 7 in each HBlank. Uncovered pixels form a vertical bar. LY 73–80 leave a gap, then WX=15 exposes eight background pixels on LY 81–95 as a ruler. The repeated view checks visibility of the effect. Use the ordinary WX0E page to inspect the isolated line.

## Timing and acquisition

The 32 KiB ROM-only image uses the enhanced CGB header flag `80` to match the motivating game. It runs in CGB mode only. It does not switch CPU speed. OAM and both maps' attributes are cleared. At the probe, LCDC=E3, SCX=2, SCY=WY=0. WX starts at 8 on rows 0–8. During HBlank on row 8 the program sets old WX, then writes new WX on row 9. The normal view restores WX=7 during HBlank on row 9 and uses a fixed background caption below the marker.

| Cases (hex) | Old → new WX (hex) | Write slots (hex, in case order) |
| --- | --- | --- |
| 00 | 08 → 07 | 17 |
| 01, 02 | 08 → 08, A7 → A7 | 17 |
| 03–06 | 08 → 07 | 15, 16, 18, 19 |
| 07–0B | 09 → 07 | 15, 16, 17, 18, 19 |
| 0C–10 | 07 → 08 | 15, 16, 17, 18, 19 |

Each trial waits in HALT with only VBlank enabled. Times count instruction completion in normal-speed M-cycles from VBlank entry, including interrupt dispatch. The WX store finishes at `19 × 114 + slot`. Adjacent slots are four dots apart. Padding equalizes the subsequent read schedule. Four independent trials per case finish reading STAT at offsets 62–65 decimal from the start of LY 9. These are nominal CPU timings. They do not directly identify the dot at which the PPU samples WX.

## Measurement serial output

The internal serial clock sends [one ASCII transcript](reference/emulators.serial) per boot, with LF line endings. It starts with `WX01` (protocol version), contains 17 rows of `case old new slot modes`, and ends with `END`. C201–C244 hold the 68 individual mode bytes in case order. Wait for C200=A5 and two displayed frames before capturing WX00. Allow 15 seconds from boot. No more serial traffic is needed for navigation.

The CPU cannot read back the rendered pixels. Serial captures the timing sweep, while the block and bar require a framebuffer or photo. [check_capture.py](check_capture.py) checks the transcript structure, optionally compares a WRAM dump and describes the marker or edge in a 5-bit .pix capture from [the SameBoy driver](../../../tools/run_sameboy.c). For example, from this directory run

```sh
python3 check_capture.py run.serial --ram run.bin --pixels run.pix
python3 check_capture.py down.serial --ram down.bin --pixels down.pix --edge
```

## Why check the picture?

In Pokémon Yellow (TAS 6985S, sample 197737), Horn Drill changes WX from 8 to 7 at PC `7DA4` on line 9. The old vibeEmu build skipped a window row. SameBoy counted the row but showed an extra bar in the reverse test. Both produced identical STAT samples. The ROM uses its own graphics.

| Measurement page | vibeEmu 59fb5f6 | SameBoy 1.0.2 |
| --- | --- | --- |
| WX00 | ![Right block](reference/vibe-wx00.png) | ![Left block](reference/same-wx00.png) |
| EDGE 0E | ![Short ruler](reference/vibe-edge.png) | ![Long bar and short ruler](reference/same-edge.png) |

[Full emulator sweep and cartridge readback](../../../dev/#window-measurement-rom)
