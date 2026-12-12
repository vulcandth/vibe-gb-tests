# Window trigger timing

WX sets the left edge of the Game Boy’s window, a layer drawn over the background. What happens when the CPU moves that edge by one pixel just as the PPU starts drawing the window?

- **WX00 (8 → 7)** moves the window left. A block shows whether the window row counter advanced as it did in the on-screen control.
- **EDGE 0E (7 → 8)** moves it right. Repeating this change on 64 lines makes an uncovered strip of background visible as a long black bar.

## Verify

Run `window_wx_trigger_timing_verify-v1-cgbBCD-agb.gbc`. Expect **TIME PASS** on all four screens. **Check the pictures as well.** Both a misplaced block and an extra bar can occur with passing timing.

| Start · WX00 | Right · WX01 | Right · WX02 | Down · EDGE 0E |
| --- | --- | --- | --- |
| ![Block on the left](reference/verify-wx00.png) | ![Block on the left](reference/verify-wx01.png) | ![Block on the right with a horizontal line near the top](reference/verify-wx02.png) | ![Only a short bar above the text](reference/verify-edge.png) |
| Left | Left, on-screen control | Right, off-screen control | Short bar only |

The verifier checks four STAT readings each for WX00, WX01 and WX02. It sends `PASS TIME WX` or `FAIL TIME WX` once, followed by LF. A mismatch also shows [TIME FAIL](reference/verify-fail.png). EDGE 0E is a visual check.

For automation, wait for `C200=A5` and two displayed frames. Capture the first page. For each button in the table, hold for three frames, release for three frames and capture again. **Up** returns to WX00. `C201–C20C` hold the twelve readings. `C212` is 0 for pass or 1 for fail.

## Measure

Run `window_wx_trigger_timing_measure-v1-cgb-agb.gbc`. Use the same four screens and button sequence as above. The bottom line now shows the **old WX, new WX and write time** in hex. Include the top and left edges of the LCD in photos.

**Left** and **Right** cycle through 17 cases. The number after `WX` is the case number. For example, `WX00 3330` means case 00, with three reads during pixel transfer (mode 3) and one in HBlank (mode 0). `08 07 T17` means the write changed WX from 8 to 7 at machine cycle 23.

**Down** repeats case `0E` on 64 lines. The ordinary `WX0E` page applies the write on just one line. If even the short bar is missing on `EDGE 0E`, check that the left edge is visible.

## Console results

CGB B, CGB C, CGB D and GBA gave the same readings on the [v1 measurement ROM](../../../dev/#window-trigger).

| Page | Bottom line | STAT | Picture |
| --- | --- | --- | --- |
| WX00 | `08 07 T17` | `3330` | Left block |
| WX01 | `08 08 T17` | `3330` | Left block |
| WX02 | `A7 A7 T17` | `3000` | Right block, black line across the screen |
| EDGE 0E | `07 08 T17` | — | Short bar only |

We have photos of the digits and shapes above, but no console transcript of the full sweep or separate photo of the single-line `WX0E` case.

The [reference renderer](check_verifier.py) uses the ROM’s tile layout and font for exact pixel positions. The photos alone cannot resolve details such as a single dark pixel at the left edge.

## How the pictures work

**Block.** On line 9 a white window covers a black background stripe. Farther down, alternating window rows have opposite patterns in the two tile addressing modes. Switching LCDC bit 4 each HBlank makes one block solid. A skipped row moves the block from left to right. The pattern repeats every two rows, so two skipped rows could look like none.

**Bar.** The ROM repeats the 7 → 8 write on lines 9–72 and restores WX to 7 during each HBlank. Lines 73–80 leave a gap. WX 15 then exposes eight background pixels on lines 81–95, forming the short reference bar.

## Timing and serial output

Both ROMs use header byte `0143=80` to match Pokémon Yellow and require CGB mode. They run at normal speed with `LCDC=E3`, SCX 2, SCY 0 and WY 0. WX starts at 8. HBlank on line 8 sets the old value. Line 9 writes the new one and restores WX to 7 in HBlank.

| Case (hex) | Old → new WX (hex) | Write times (hex) |
| --- | --- | --- |
| 00 | 08 → 07 | 17 |
| 01, 02 | 08 → 08, A7 → A7 | 17 |
| 03–06 | 08 → 07 | 15, 16, 18, 19 |
| 07–0B | 09 → 07 | 15, 16, 17, 18, 19 |
| 0C–10 | 07 → 08 | 15, 16, 17, 18, 19 |

Each trial waits in HALT for VBlank. The WX write finishes `19 × 114 + write time` machine cycles after VBlank entry, including interrupt dispatch. Adjacent times are four dots apart.

Four trials per case finish reading STAT at machine cycles 62, 63, 64 and 65 (decimal) of line 9. These are CPU timings. They do not tell us the exact dot when the PPU sampled WX.

The measurement ROM sends the header `WX01` (protocol version 1), 17 lines of `case old new time modes` and `END`, each followed by LF. `C201–C244` hold 68 mode bytes in case order. Allow 15 seconds from boot. As with the verifier, wait two displayed frames after `C200=A5` before capturing the screen.

[Emulator transcript](reference/emulators.serial) · [Timing code](timing.asm) · [Pass criteria](verdict.asm) · [Pokémon Yellow, photo IDs and emulator differences](../../../dev/#window-trigger)
