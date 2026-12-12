# Top-edge sprites as OAM DMA ends

Can the Game Boy draw one of two sprites when a transfer to sprite memory ends during the search for sprites on the second scanline? This test moves the transfer by one CPU machine cycle at a time. The middle setting comes from [Pokémon Silver](../../../dev/#top-edge-sprites).

## Verify

Run `oam_dma_top_edge_sprite_pixels_verify-v1-cgbBCD-agb.gbc` in CGB mode. No buttons are needed. **Check both the timing and the picture.** Look just above the title for a short dash. On row 286, only the left sprite should appear.

| Pass | Example failure on SameBoy 1.0.2 |
| --- | --- |
| ![TIME PASS with a dash at the top and 08 at 286](reference/verify-pass.png) | ![TIME FAIL without a top dash and 06 at 286](reference/verify-fail.png) |

The ROM sends `PASS TIME TOP` if all six counts match and every timing sweep is valid. Otherwise it sends `FAIL TIME TOP`. Each line ends in LF. The CPU cannot read the rendered pixels. Even with a timing pass, a missing or extra dash fails the test.

For automation, wait for the serial verdict and `C200=A5`, allow two more displayed frames, then compare the full 160 × 144 image with the pass picture. Allow 15 seconds for completion. Treat a timeout as an incomplete run.

## Console results

CGB B, CGB C, CGB D and GBA all showed the same six rows on **TOP 01**. The dash at the top comes from the actual 286 trial on line 1. Each lower row repeats its setup twice, so each visible sprite draws two short horizontal marks.

| Row | Sprites in range | Transfer | Count (hex) | Dashes |
| --- | --- | --- | --- | --- |
| OFF | Neither | None during selection | `06` | None |
| ONE | Left | None during selection | `08` | Left |
| BOTH | Both | None during selection | `0B` | Both |
| 282 | Both | One machine cycle early | `0B` | Both |
| 286 | Both | Silver timing | `08` | Left |
| 290 | Both | One machine cycle late | `06` | None |

The photos establish the readings and dash patterns. The [reference renderer](check_verifier.py) uses the ROM’s font and the positions and widths of its stripes to reconstruct the verifier pictures. The photos do not resolve individual pixel boundaries.

## Measure

Run `oam_dma_top_edge_sprite_pixels_measure-v1-cgb-agb.gbc` in CGB mode. Photograph the whole screen when **TOP 01** or **CHECK** appears. Include the very top edge, especially if its dash differs from the lower repeats on row 286.

The right column counts how many of 16 STAT reads found the PPU still drawing **line 1**. A larger count means HBlank started later. The photographed readings correspond to this measurement line, with the fault byte first and the counts in screen order.

```text
TOP 01 00 06 08 0B 0B 08 06
```

[Measurement hash, photo IDs and emulator runs](../../../dev/#top-edge-sprites)

## Timing and output

The three launch labels are decimal LCD dots on line 153, measured in vibeEmu immediately after the CPU writes `FF46`. Each step is four dots. The ROM runs at normal speed with `LCDC=E3`, zero scroll, WX 7 and WY 144. It preloads the sprite list in VBlank, then copies the same list from `C300` at the chosen time. Controls redirect the timed write to scratch HRAM.

OAM slots 8 and 9 contain the right and left sprites respectively. Both use raw Y 12, so only the bottom four rows are on screen. Tile row 5 draws the dashes on line 1. The lower repeats move the sprites and the launch together. They test ordinary scanlines and cannot establish what happened at the frame boundary on their own.

The ROM samples STAT once per frame for 16 frames per case. The sample moves four dots later each frame, independently of launch time. **CHECK** means a series failed to start in mode 3, end in mode 0 or transition cleanly between them.

`C201` holds the fault byte (`00` for a valid sweep, `01` for CHECK). `C202–C207` hold the six counts. Wait two displayed frames after `C200=A5` for a screenshot.

[Timing code](main.asm) · [Display and serial output](ui.asm)
