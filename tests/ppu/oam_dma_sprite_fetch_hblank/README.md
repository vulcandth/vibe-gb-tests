# OAM DMA and HBlank

Transferring sprite data to OAM can change how long the PPU spends drawing. A longer drawing phase leaves less time for HBlank on the same scanline. This test measures the start of HBlank at 24 transfer times in each of three situations.

| Display | Transfer timing | Line measured |
| --- | --- | --- |
| `SCAN` | Around sprite selection on line 40 | 40 |
| `NEXT` | During drawing on line 39 | 40 |
| `TOP` | Near the end of VBlank, after drawing sprites on line 143 | 0 of the next frame |

## Verify

Run `oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc`. Allow about seven seconds after startup. The ROM selects CGB or GBA from bit 0 of register B at cartridge entry. A pass requires valid calibration and three matching checksums. **Only NEXT differs on GBA.**

| CGB B/C/D | GBA | Example of failed calibration |
| --- | --- | --- |
| ![PASS CGB, 07C8 3C53 5659](reference/verify-pass-cgb.png) | ![PASS GBA, 07C8 AAC4 5659](reference/verify-pass-gba.png) | ![FAIL CGB, flag 02, empty and full both 08](reference/verify-fail-calibration.png) |

The pass pictures are vibeEmu captures checked against a separate renderer. The serial verdict is sufficient. Expect one of these lines, terminated by LF.

```text
PASS CGB 07C8 3C53 5659 00
PASS GBA 07C8 AAC4 5659 00
```

On `FAIL`, read the last byte first. `00` means the controls worked but a checksum differed. `01` means the samples missed the drawing-to-HBlank transition. `02` means the loaded control took no longer than the empty one. With either fault, the checksums are unreliable.

## Measure

Run `oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc`. The summary shows a checksum for each group of 24 readings (SCAN, NEXT and TOP). Press **Right** for point `00`. **Left** and **Right** browse the points through `17` (hex). **B** returns to the summary. If you see `CHECK`, record the flag and both control values.

![MEASURE summary](reference/measure-summary.png) ![One launch point with three readings](reference/measure-point.png)

The serial summary starts with `MEASURE` in place of `PASS` or `FAIL`. It is followed by 24 lines of `point SCAN NEXT TOP`. For example, CGB C showed `00 17 08 18` at the first point.

## Console results

| Console | SCAN | NEXT | TOP | Evidence |
| --- | --- | --- | --- | --- |
| CGB B | `07C8` | `3C53` | `5659` | Reported summary |
| CGB C | `07C8` | `3C53` | `5659` | Summary and [24 readings transcribed from photos](reference/cgb-c-hardware.tsv) |
| CGB D | `07C8` | `3C53` | `5659` | Reported summary |
| GBA | `07C8` | `AAC4` | `5659` | Reported summary and photos of points `02` and `08` |

The GBA and CGB C differed on `NEXT` at both photographed points. At `02` the GBA read `18` and CGB C read `08`. At `08` those values were reversed.

The consoles ran the [original v1 measurement ROM](https://github.com/vulcandth/vibe-gb-tests/tree/03c76a51dd7905b93dce416d223f69c9b21cb012/dist). Both v3 ROMs retain the scene and timing code. [Comparison of v1 and v3 readings](../../../dev/#hblank)

## How the test works

At normal CPU speed, one machine cycle (M-cycle) lasts four LCD dots. The ROM uses 8×8 sprites, zero scroll and no window. It restores the old sprite list during VBlank.

An LY=LYC interrupt wakes the CPU from HALT and starts a timed routine in cartridge ROM. DMA reads a second list from WRAM while the stack and samples stay in HRAM.

The table counts NOPs from entry to the selected routine up to the DMA instruction. Point `p` runs from 0 to 23 decimal. The interrupt, vector jump and write take additional time.

| Case | Interrupt line | NOPs | Old sprites |
| --- | --- | --- | --- |
| SCAN | 39 | `100 + p` | Every other entry is eligible on line 40. |
| NEXT | 39 | `18 + 2p` | Five sprites span lines 39 and 40. |
| TOP | 152 | `114 + 100 + p` | Entries alternate between lines 0 and 143. An extra frame lets the PPU draw line 143 with this list. |

The routine shortens the delay after the write as the launch moves later. Each trial reads STAT 12 times, four M-cycles apart. Four trials shift the first read by 0, 1, 2 and 3 M-cycles.

The ROM counts the reads during drawing (mode 3) before HBlank (mode 0) and adds the four counts. A larger sum means later HBlank. The measurement has four-dot resolution and cannot identify individual sprite pixels.

The controls omit the timed transfer. One list has no eligible sprites and the other has 40, of which the PPU can select ten. Each group’s checksum is CRC-16/CCITT-FALSE over its 24 sums in launch order.

[Sprite lists](main.asm) · [Timing](probes.asm) · [Pass criteria](verdict.asm) · [Serial format](report.asm)

## Debugger

Addresses and byte values are hexadecimal. Serial output finishes before the ROM sets the ready byte.

| WRAM | Value |
| --- | --- |
| `C200` | `A5` when the result screen is enabled |
| `C201` | Fault flag. `02` takes precedence over `01`. |
| `C202–C203` | Empty and loaded controls |
| `C204–C21B`, `C21C–C233`, `C234–C24B` | SCAN, NEXT and TOP readings |
| `C251–C256` | Three checksums, high byte first |
| `C257` | Summary `00` or point number plus one |
| `C259` | CGB `00` or GBA `01` |
| `C25A` | Verifier only. Zero passes, any other value fails. |

[Capture a run in SameBoy](../../../dev/#capture-with-sameboy)
