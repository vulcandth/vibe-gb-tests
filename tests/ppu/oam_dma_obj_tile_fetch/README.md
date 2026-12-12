# Sprite tile fetch during OAM DMA

Which graphics does the Game Boy draw if a transfer to sprite memory starts after the PPU has selected two sprites but before it has fetched all their graphics? **BUS 01** marks the possible sources with different dashes. It recreates two [Pokémon Crystal scenes](../../../dev/#sprite-tile-fetch) using original tiles.

## Record a result

Run `oam_dma_obj_tile_fetch_measure-v1-cgb-agb.gbc`. This is a measurement ROM. We have no console results yet.

1. Wait for **BUS A**. Photograph the entire screen, including the bottom **GAME** row.
2. Press **Right** for **BUS B** and take a second photo. **Left** returns to A.
3. Report the model and revision. Keep both photos even if a row is empty or the title says **ERR**.

On A, look near the left edge. On B, look just left of the labels. **CTRL** should show two long dashes side by side, repeated on two lines. It runs without an overlapping transfer. The five numbered rows move the transfer by one CPU machine cycle at a time. Each runs twice to make the marks easier to see.

**GAME** runs once on the original scanline, line 129. Compare it with **126**, which uses the same launch time higher up the screen. Check each sprite separately. A long dash is six pixels wide, a short dash is four, and a split dash has two pairs of pixels with a gap. A blank is also a useful result.

## Emulator predictions

| Emulator settings | A | B |
| --- | --- | --- |
| vibeEmu CGB | ![A, GAME long and short](reference/cgb-a.png) | ![B, GAME split and short](reference/cgb-b.png) |
| vibeEmu AGB and all SameBoy models tested | ![A, GAME long and short](reference/agb-a.png) | ![B, GAME two short](reference/agb-b.png) |
| Gambatte CGB and AGB | ![A, GAME long and blank](reference/gambatte-a.png) | ![B, GAME both blank](reference/gambatte-b.png) |

All three emulators show **0505** on both pages. Those numbers measure drawing time. Only the picture tells us which graphics appeared. [Builds, trace and controls](../../../dev/#sprite-tile-fetch)

## How it works

The transfer copies the same list already in OAM. Slots 8 and 9 contain the visible sprites. The first eight slots put other data on the OAM bus during the transfer. The normal sprite tiles draw long dashes. The competing tile numbers draw short ones. A split dash marks a fetch that used an earlier sprite’s Y and X coordinates as the tile number and flags.

The labels 118–134 give the decimal dot on the target line when vibeEmu finishes the write to `FF46`. The ROM runs at normal speed with the window starting at the left edge. It uses the same positions as the trace on GAME. On higher lines it moves the two sprites up and hides the earlier entries, preserving their marker pattern.

## Timing and serial output

On line 129, the ROM reads STAT once per frame at 16 successive offsets four dots apart. The two hex bytes in the title count how many reads fell in drawing mode, first for the control and then for the transfer at dot 126. **ERR** means a sweep failed to start in mode 3, end in mode 0 or make a single clean transition.

The ROM sends one ASCII line ending in LF. The five hex bytes after `BUS 01` are the error flag, A control, A transfer, B control and B transfer. The emulator runs produced the following line.

```text
BUS 01 00 05 05 05 05
```

Allow 15 seconds for the line and `C200=A5`. The same five bytes are at `C201–C205`. Page `C206` is 0 for A or 1 for B. Wait two displayed frames after completion. Capture A, hold Right for three frames, release for three and capture B.

[Timing code](main.asm) · [Display](display.asm) · [Capture decoder](check_capture.py)
