# Sprite tile fetch during OAM DMA

The Game Boy has already chosen two sprites for the line when the CPU starts a transfer to sprite memory (OAM). Which graphics reach the screen? BUS 01 recreates two [Pokémon Crystal scenes](../../../dev/#sprite-tile-fetch) with original dash patterns.

## Verify BUS 01

Run `oam_dma_obj_tile_fetch_verify-v1-cgbBCD-agb.gbc` in CGB mode. Look for **TIME PASS** and compare **both pages** with the row for your console. The page letter is at the bottom left. Press **Right** for B and **Left** for A.

| Console | A | B |
| --- | --- | --- |
| CGB B, C or D | ![A, four small strokes at 118](reference/verify-cgb-a.png) | ![B, only the right sprite remains below CTRL](reference/verify-cgb-b.png) |
| GBA | ![A, split right marker at 122](reference/verify-gba-a.png) | ![B, two short dashes at GAME](reference/verify-gba-b.png) |

On A, check **118** closely. Each line has four small strokes. On B, check the **left** half of each pair below CTRL. It stays blank on CGB and has ink on GBA. A missing or extra mark fails the test even if the timing passes.

The ROM sends `PASS TIME BUS` if all four timing sweeps are valid and each counts five reads during drawing. Otherwise it shows **TIME FAIL** and sends `FAIL TIME BUS`. The CPU cannot check the finished picture.

## Console results

We ran `oam_dma_obj_tile_fetch_measure-v1-cgb-agb.gbc` on an MBC3000. All four consoles showed **0505** on BUS A and BUS B. The two lines for each numbered trial agreed. GAME matched 126. The GBA operator reported no flicker and separately confirmed A’s CTRL, 118 and 122 by eye.

Each cell lists the two sprites from left to right. **L** is one long dash, **S** one short dash, **D** two small strokes separated by a gap, and **–** a blank.

| Page | CTRL | 118 | 122 | 126 | 130 | 134 | GAME |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CGB, page A | LL | DD | LS | LS | LD | LD | LS |
| CGB, page B | LL | –D | –S | –S | –D | –D | –S |
| GBA, page A | LL | DD | LD | LS | LS | LD | LS |
| GBA, page B | LL | DD | SD | SS | DS | DD | SS |

Here A and B name pages. The CGB rows apply to all three measured revisions. The exact GBA CPU revision is unknown.

| Console | Photo ID for A | Photo ID for B |
| --- | --- | --- |
| CGB B | 1797111318585 | 1797111325437 |
| CGB C | 1797111350680 | 1797111359844 |
| CGB D | 1797111402312 | 1797111408971 |
| GBA | 1797111138253 | 1797111148712 |

The photos show the measurement ROM. We [reconstructed the verifier pictures](check_verifier.py) from the visible shapes, the tile masks and the verifier font. We did not capture console serial data or individual LCD pixels. [Measurement hash and emulator runs](../../../dev/#sprite-tile-fetch)

## How BUS 01 works

CTRL draws without an overlapping transfer. The five numbered trials move the transfer by one CPU machine cycle each. The labels give the decimal dot at which vibeEmu finishes writing `FF46`. GAME runs once on line 129 at the same launch time as 126.

The transfer copies the list already in OAM. Slots 8 and 9 supply the two selected sprites. An ordinary fetch gives a long dash. Earlier slots put competing words on the bus. Their tile numbers can give short dashes. Reading a Y coordinate and X coordinate as a tile number and flags can give a split dash. Several byte combinations can give the same picture. A blank alone cannot tell us whether the fetch happened.

## MAP 01

Run `oam_dma_obj_tile_source_measure-v1-cgb-agb.gbc`. Photograph **MAP A**, press **Right**, then photograph **MAP B**. Include the bottom GAME row and the title on both. Report the console revision and any flicker. This follow-up has no hardware verdict yet.

Both pages use BUS B’s positions. On **MAP A**, every row of every sprite tile in both VRAM banks has ink. A different tile, vertical flip or bank can no longer produce an entirely transparent row. On **MAP B**, every word in the first eight OAM slots also contains the same two bytes, `00 09`. If only B restores the left mark, the preceding data matters. If both stay blank, choosing a different intact tile row alone cannot explain it.

| Shape within one sprite | Tile numbers in decimal |
| --- | --- |
| Long | 32, 33 |
| Short | 4–7, 12–15 |
| Split | 0, 60, 68, 76, 84 |
| One dot at each end | 9, 72, 80 |
| Two dots at each end | 255 |
| Solid | All others |

[MAP tile patterns and setup](source.asm) · [Emulator predictions](../../../dev/#map-01)

## Timing and automation

On line 129 each sweep samples STAT once per frame at 16 offsets four dots apart. The measurement title counts mode 3 reads for CTRL and the transfer at 126 in hex. **ERR** means the sweep did not start in mode 3, end in HBlank or make a single transition.

Each ROM sends one ASCII line ending in LF. The measurement lines start with `BUS 01` or `MAP 01` followed by five hex bytes. For example, `BUS 01 00 05 05 05 05` reports no error, then A control, A transfer, B control and B transfer.

Allow 15 seconds for the line and `C200=A5`. A timeout is incomplete. The five bytes are at `C201–C205` in all builds. Page `C206` is 0 for A or 1 for B. Wait two displayed frames, capture A, hold Right for three frames, release for three and capture B.

[Timing code](main.asm) · [Display](display.asm) · [Measurement decoder](check_capture.py)
