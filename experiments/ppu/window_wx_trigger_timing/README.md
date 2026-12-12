# Window WX trigger timing

Does the PPU start the window and advance its row when software changes WX at the left edge of the screen? The motivating trace is Pokémon Yellow, glitchless TAS 6985S, input sample 197737. During Horn Drill, the write at PC `7DA4` changes WX from 8 to 7 on LY 9. The emulators disagree about the pixels on that line and the position of subsequent window rows. This standalone experiment isolates the register change. It uses no game assets.

**Hardware observations are pending.** This is a measurement ROM. There is no pass/fail verdict or verified revision yet.

## On a console

Build `make build/window_wx_trigger_timing_measure-v1-cgb-agb.gbc` from the repository root. Cold boot on a CGB or GBA. No link partner is needed. After **WAIT**, allow the picture to settle.

1. Photograph **WX00**. Include the block, both lines of text and the top of the LCD. Record whether the block is left, right, striped or missing.
2. Press **Down** once. Photograph **EDGE 0E** with the **left edge of the LCD** in view. A short black reference bar should be visible near the bottom left, above the text. Record whether a long bar appears above it. If the short bar is missing, the result may be obscured.
3. Press **Up** to return to WX00. Tap **Right** twice, checking **WX01** and **WX02** in turn. WX01 holds the window on screen and should give a left block. WX02 puts it off screen for line 9 and should give a right block. If either control differs, photograph it and treat the block interpretation as uncertain.

Label captures with the console revision. **Left** and **Right** wrap around all 17 cases. For a full sweep, record the block side and four mode digits on each page. Preserve unusual readings, including any flicker. The LCD restarts briefly on page changes.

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

## Automation

The internal serial clock sends [one ASCII transcript](reference/emulators.serial) per boot, with LF line endings. It starts with `WX01` (protocol version), contains 17 rows of `case old new slot modes`, and ends with `END`. C201–C244 hold the 68 individual mode bytes in case order. Wait for C200=A5 and two displayed frames before capturing WX00. Allow 15 seconds from boot. No more serial traffic is needed for navigation.

The CPU cannot read back the rendered pixels. Serial captures the timing sweep, while the block and bar require a framebuffer or photo. [check_capture.py](check_capture.py) checks the transcript structure, optionally compares a WRAM dump and describes the marker or edge in a 5-bit .pix capture from [the SameBoy driver](../../../tools/run_sameboy.c). For example, from this directory run

```sh
python3 check_capture.py run.serial --ram run.bin --pixels run.pix
python3 check_capture.py down.serial --ram down.bin --pixels down.pix --edge
```

## Emulator predictions

The final image has SHA-256 `01d7a51ea40d80f66ac3d0f1874742619a2e079338d235252955d86c77834360`. The runs used model-specific boot ROMs, captured every page after press and release, checked wraparound and returned to WX00. The extra Down view was captured separately.

| Emulator | Profiles run | WX00 | WX0E, black pixels on LY 9 | EDGE 0E |
| --- | --- | --- | ---: | --- |
| vibeEmu 59fb5f6 | CGB 0/A/B/C/D/E, AGB0, AGB | Right, black line | 0 | Short ruler only |
| SameBoy 1.0.2 (5b88346) | CGB 0/A/B/C/D/E, AGB-A, GBP-A | Left, one black pixel | 8 | Long bar and short ruler |

| View | vibeEmu AGB | SameBoy AGB-A |
| --- | --- | --- |
| WX00 | ![Right block](reference/vibe-wx00.png) | ![Left block](reference/same-wx00.png) |
| EDGE 0E | ![Short ruler](reference/vibe-edge.png) | ![Long bar and short ruler](reference/same-edge.png) |

All 16 runs produced the same serial transcript. Cases 02 and 09 read `3000`, all others read `3330`. Both emulators put the block on the right for 02 and 09, and on the left for every other case except the disputed 00. On 0E the isolated difference is confined to x=0–7 on LY 9. The other 15 ordinary pages matched pixel for pixel. The matching STAT samples on WX00 are why the visual measurement matters.

## Cartridge readback

Two writes of the [initial build](https://github.com/vulcandth/vibe-gb-tests/commit/c290227b02b400d7420b790b7aa1e749f7989b29) through a Joey Jr returned zeros at `2000–203F`, changing 20 bytes of the font despite a valid header. The cause is unknown. The current layout places the font at `2100` and leaves the affected range unused. The timed routines are byte-identical. All 16 profiles produced the same frames and serial data as before the move. Check the entire cartridge against the image hash before collecting results.
