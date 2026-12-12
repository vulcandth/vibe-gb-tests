# Top-edge sprites as OAM DMA ends

Can the Game Boy draw one of two sprites when a transfer to sprite memory ends during the search for sprites on the second scanline? This test moves the transfer by one CPU machine cycle at a time. The middle setting comes from [Pokémon Silver](../../../dev/#top-edge-sprites).

## Measure

Run `oam_dma_top_edge_sprite_pixels_measure-v1-cgb-agb.gbc` in CGB mode. Wait for **TOP 01** and photograph the whole screen, including its top edge. No buttons are needed. If you get **CHECK**, record that screen too.

The tiny mark at the very top is the actual **286** trial on line 1. It may be absent. The middle column repeats each setup on two lower scanlines to make short dashes easier to see. Look for a left dash, a right dash, both or neither. A difference between the top and the lower repeats is worth reporting.

| Row | Setup |
| --- | --- |
| OFF | Both sprites hidden. No overlapping transfer. |
| ONE | Left sprite only. No overlapping transfer. |
| BOTH | Both sprites in range. No overlapping transfer. |
| 282 | Both in range. Transfer starts one machine cycle earlier than in Silver. |
| 286 | Both in range. Same transfer timing as Silver. |
| 290 | Both in range. Transfer starts one machine cycle later. |

The right column measures how long the PPU kept drawing **line 1**. The hex number counts how many of 16 STAT reads found the PPU still drawing. A larger count means HBlank started later. Compare the numbers with OFF, ONE and BOTH. The CPU cannot read the pixels, so please report the dashes as well.

## Emulator predictions

We have no console results yet. Both emulators agree on the controls, 282 and 290. They differ on **286** and the mark at the top.

| vibeEmu | SameBoy |
| --- | --- |
| ![TOP 01 with a left dash and 08 at 286](reference/vibe.png) | ![TOP 01 with no dash and 06 at 286](reference/sameboy.png) |
| Left dash, `08` | No dash, `06` |

[Models, boot ROMs and build details](../../../dev/#top-edge-sprites)

## Timing and output

The three launch labels are decimal LCD dots on line 153, measured in vibeEmu immediately after the CPU writes `FF46`. Each step is four dots. The ROM runs at normal speed with `LCDC=E3`, zero scroll, WX 7 and WY 144. It preloads the sprite list in VBlank, then copies the same list from `C300` at the chosen time. Controls redirect the timed write to scratch HRAM.

OAM slots 8 and 9 contain the right and left sprites respectively. Both use raw Y 12, so only the bottom four rows are on screen. Tile row 5 draws the dashes on line 1. The lower repeats move the sprites and the launch together. They test ordinary scanlines and cannot establish what happened at the frame boundary on their own.

The ROM samples STAT once per frame for 16 frames per case. The sample moves four dots later each frame, independently of launch time. **CHECK** means a series failed to start in mode 3, end in mode 0 or transition cleanly between them.

Serial output is one ASCII line ending in LF, with hex bytes in this order.

```text
TOP 01 fault off one both dot282 dot286 dot290
```

`C201` holds the fault byte (`00` for a valid sweep, `01` for CHECK). `C202–C207` hold the six counts. Wait two displayed frames after `C200=A5` for a screenshot.

[Timing code](main.asm) · [Display and serial output](ui.asm)
