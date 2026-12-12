# OAM DMA at frame start and during sprite fetch

The first part times the first two lines of a frame while DMA replaces the sprite list. The second part starts DMA while the PPU fetches sprite graphics. The consoles agreed on the timing but drew different patterns.

## Verify

Run `oam_dma_frame_start_and_obj_fetch_pixels_verify-v1-cgbBCD-agb.gbc`. The ROM draws `WORD DMA` automatically. **Check the footer and the dashes.** Count columns from the left, starting at 1. All twelve rows should look alike.

| CGB B/C/D | GBA |
| --- | --- |
| ![TIME PASS and ten columns](reference/verify-pass-cgb.png) | ![TIME PASS with gaps at columns 6 and 10](reference/verify-pass-gba.png) |
| Ten columns | Eight columns. A gap after the fifth, and no tenth column. |

The footer must read `TIME PASS`. The ROM can check the timing, but only a screen capture or a person can check the pattern. The reference images combine the observed columns with the verifier’s font.

The verifier sends one LF-terminated line. Expect the line for your model, then wait for `C300=A5` and two displayed frames before comparing the picture.

```text
PASS TIME CGB 4A4A 4A4A 081C 00
PASS TIME GBA 4A4A 4A4A 081C 00
```

`FAIL TIME` gives the actual values in the same order. They are the two row checksums, the empty and loaded controls joined together (`08` and `1C`), and the fault flag. A nonzero flag means the timing measurement failed.

## Measure

Run `oam_dma_frame_start_and_obj_fetch_pixels_measure-v1-cgb-agb.gbc`.

1. Record the **EDGE 01** summary. If it shows **CHECK**, include the control values.
2. Press **Right three times** and record **WORD DMA**.
3. If the pattern is hard to see, press **Right** once more. **WORD CTRL** should show all ten columns on either model.

| Summary | WORD DMA on CGB | WORD DMA on GBA | WORD CTRL |
| --- | --- | --- | --- |
| ![EDGE 01 and timing values](reference/summary-4a4a.png) | ![Ten columns](reference/word-ten.png) | ![Eight columns](reference/word-eight.png) | ![Ten reference columns](reference/word-control.png) |

**Left** and **Right** cycle through the five pages. On **ROW0** and **ROW1**, use **Up** and **Down** to change the transfer time (`00–0F`). The pixels above the horizontal guide repeat the trial live. `TIME` is the stored reading. **A** switches to a control with all ten sprites loaded in advance and shows its time.

## Console results

Each console ran the [v1 measurement ROM](../../../dev/#frame-start-and-sprite-fetch) on an MBC3000. We have photos of the summary and the pattern, but no console readings for individual transfer times.

| Console | ROW0 | ROW1 | CTRL | WORD DMA columns | Photo IDs, summary / pattern |
| --- | --- | --- | --- | --- | --- |
| CGB B | `4A4A` | `4A4A` | `081C` | 1–10 | 1000009647 / 1000009648 |
| CGB C | `4A4A` | `4A4A` | `081C` | 1–10 | 1000009643 / 1000009644 |
| CGB D | `4A4A` | `4A4A` | `081C` | 1–10 | 1000009645 / 1000009646 |
| GBA | `4A4A` | `4A4A` | `081C` | 1–5, 7–9 | 1000009649 / 1000009650 |

## How the test works

**ROW0 and ROW1.** Ten sprites on line 143 are replaced by ten at the top of the next frame. An LY=LYC interrupt on line 152 or 153 starts the timed routine for row 0 or 1 respectively. The ROM tests 16 launch times one machine cycle apart.

For each launch time the ROM repeats the trial at four STAT read offsets. It counts the samples taken during drawing (mode 3) before HBlank (mode 0) and adds the four counts. A larger sum means later HBlank. Each row checksum is CRC-16/CCITT-FALSE over 16 sums in launch order.

**WORD DMA.** Before each target line, the ROM restores ten sprites at fixed X positions. During drawing, it starts another transfer with repeating tile and flag bytes. The dashes reveal which sprites still draw on lines 40, 46, …, 106.

**WORD CTRL** changes only the destination of the second write from the DMA register (`FF46`) to scratch RAM (`FF90`).

[Sprite setup](main.asm) · [Timing](timing.asm) · [Pass criteria and serial format](report.asm)

## Measurement data

The first serial line begins with `EDGE 01` instead of `PASS TIME` and carries the same fields. The next 16 lines give `phase ROW0 ROW1` in hex. [vibeEmu transcript](reference/vibe-cgb-c-serial.txt) · [SameBoy transcript](reference/same-cgb-c-serial.txt)

| WRAM | Value |
| --- | --- |
| `C300` | `A5` when ready |
| `C301` | `00` valid, `01` missed the transition to HBlank, `02` loaded control no later than empty |
| `C302–C303` | Empty and loaded controls |
| `C304–C313`, `C314–C323` | ROW0 and ROW1 readings |
| `C324–C327` | Two checksums, high byte first |
| `C328–C32A` | Page (0–4), phase and reference toggle |

[Compare emulator runs](../../../dev/#frame-start-and-sprite-fetch) · [Test a single sprite](../oam_dma_release_sprite_selection/)
