# Sprite selection as OAM DMA ends

Does the PPU still pick up a sprite as a transfer to sprite memory finishes? This test reproduces three DMA timings from [Pokémon Gold](https://github.com/vulcandth/vibeEmu/issues/471#issuecomment-7572718334). It compares the time drawing ends with one sprite in range and with that same sprite hidden.

## Verify

Run `oam_dma_release_sprite_selection_verify-v1-cgbBCD-agb.gbc`. CGB B/C/D and GBA should show **PASS SLOT** and three identical results.

![PASS SLOT with Y 4F49 in scenes A, B and C](reference/verify-pass.png)

- `Y` means the sprite delayed HBlank at the launch time seen in the game.
- `4F49` is a checksum that also covers nearby launch times and sprite slots.

The ROM sends `PASS SLOT` or `FAIL SLOT` followed by LF. A pass requires valid calibration, `Y` and checksum `4F49` in each scene. The serial verdict is sufficient. For a screenshot, wait one displayed frame after `C200=A5`.

## Measure

Run `oam_dma_release_sprite_selection_measure-v1-cgb-agb.gbc`. Record the **SLOT 01** summary. If a row differs or you see **CHECK**, press **Right** six times and record each detail page. **Left** goes back.

| Summary letter | At the chosen STAT read |
| --- | --- |
| `Y` | Drawing finished with the sprite hidden but continued with it in range. |
| `N` | Both trials reached HBlank. |
| `X` | The hidden trial was still drawing, or a fault invalidated the run. |

The summary rows **A, B, C** are scenes. On a detail page, the **title** identifies the scene and the **rows** identify sprite slots. `B` means the slot before the target, `A` means the target itself and `N` means the next slot.

Each row shows the hidden and visible results as two five-bit masks. Bit 0 is the earliest launch, bit 2 is the game timing and bit 4 is the latest. A set bit means STAT still reported drawing (mode 3).

For example, the target row `A 00 07` shows that all five hidden trials had reached HBlank. With the sprite in range, the first three were still drawing.

There are two pages per scene. `TAIL 0` ends the DMA source with `00 00`. `TAIL 1` replaces those bytes with `10 60`. They are normally the tile and flags of hidden entry 39, but could also represent a Y/X pair. The summary letter uses the target slot at the game timing on `TAIL 0`. Both pages contribute to the checksum.

## Console results

All three scenes read **Y 4F49** on CGB B, CGB C, CGB D and GBA. The same MBC3000 ran the [v1 measurement ROM](../../../dev/#sprite-selection) on all four. We have a photo of the GBA summary and matching reports for the CGBs. We did not collect the individual masks or calibration times on hardware.

## How the test works

Each scene varies the launch by −8, −4, 0, +4 and +8 LCD dots. The table gives the middle launch traced in vibeEmu, immediately after the write to `FF46`. Lines and slots start at zero. The Y/X values are raw OAM bytes in hex.

| Scene | Movie sample | Line / dot | Line tested | Slots (target in bold) | Y / X |
| --- | ---: | --- | ---: | --- | --- |
| A | 602,512 | 153 / 282 | 1 | 6, **7**, 8 | 0D / 4E |
| B | 602,533 | 152 / 274 | 0 | 2, **3**, 4 | 0E / 12 |
| C | 602,534 | 153 / 274 | 1 | 2, **3**, 4 | 0C / 0B |

**Calibration.** The CPU cannot read the drawn pixels. It samples STAT at 16 times, four dots apart, with the sprite preloaded or hidden. Both sets must begin in mode 3 and end in HBlank. The ROM selects the first time that separates the two. During calibration the timed write goes to scratch HRAM instead of `FF46`.

**Transfer.** Each trial starts with all sprites hidden. An LY=LYC interrupt starts the delay leading to the transfer from `C300`. Code at `FF80` writes `FF46` at `FF82` and waits in HRAM. The new list has one solid sprite or the same sprite with Y set to zero. The ROM varies the launch but holds the STAT read fixed.

Each scene takes 60 trials (5 times × 3 slots × 2 tails × 2 visibility settings).

The setup uses `LCDC=E3`, zero scroll, WX 7 and WY 144. It isolates the sprite with a solid tile. [Game Boy Player footage and emulator runs](../../../dev/#sprite-selection) provide a separate check against the actual game.

## Measurement data

The first serial line is `SLOT 01 fault calA calB calC`. Six lines follow in page order, one per scene and tail combination. Each starts with a space, then six hex bytes in display order. Lines end in LF. Each scene’s CRC-16/CCITT-FALSE covers its 12 mask bytes, `TAIL 0` first.

| WRAM | Value |
| --- | --- |
| `C200` | `A5` when ready |
| `C201` | `00` valid, `01` calibration failed or STAT returned mode 1 or 2 |
| `C202–C204` | Selected sample indices for scenes A, B and C |
| `C205–C228` | 36 masks in display order |

[Timing and calibration](main.asm) · [Verdict and display](ui.asm) · [vibeEmu transcript](reference/vibe.serial) · [SameBoy transcript](reference/sameboy.serial)
