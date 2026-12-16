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

**Does the blank left mark on BUS B return if every sprite tile row has ink?** Yes. CGB B, C and D all show a split left mark below CTRL. This rules out a completely missing sprite in the all-ink trial. Several tile numbers still give that same shape.

Run `oam_dma_obj_tile_source_verify-v1-cgbBCD-agb.gbc`. Check **TIME PASS** and both pictures. Press **Right** for B. The ROM checks the same four timing sweeps as BUS and sends `PASS TIME MAP` or `FAIL TIME MAP`.

| Console | MAP A | MAP B |
| --- | --- | --- |
| CGB B, C or D | ![Left mark split below CTRL](reference/verify-map-cgb-a.png) | ![Both split below CTRL](reference/verify-map-cgb-b.png) |
| GBA | ![Both short at GAME](reference/verify-map-gba-a.png) | ![Both split below CTRL](reference/verify-map-gba-b.png) |

The [console photos](../../../dev/dma_triplet/#console-results) show `0505` on both pages. Both lines of each numbered trial agree. The letters use the BUS key above.

| Page | CTRL | 118 | 122 | 126 | 130 | 134 | GAME |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CGB, A | LL | DD | DS | DS | DD | DD | DS |
| GBA, A | LL | DD | SD | SS | DS | DD | SS |
| Both, B | LL | DD | DD | DD | DD | DD | DD |

Use `oam_dma_obj_tile_source_measure-v1-cgb-agb.gbc` for the raw counts. Both pages keep BUS B’s sprite positions and fill all tile rows in both VRAM banks. Page A keeps the competing data. Page B sets every word in the first eight OAM slots to `00 09`.

| Shape within one sprite | Tile numbers in decimal |
| --- | --- |
| Long | 32, 33 |
| Short | 4–7, 12–15 |
| Split | 0, 60, 68, 76, 84 |
| One dot at each end | 9, 72, 80 |
| Two dots at each end | 255 |
| Solid | All others |

[MAP tile patterns and setup](source.asm) · [Emulator runs](../../../dev/#map-01)

## TAG 01

**Can the graphics chip reuse an earlier OAM read while DMA is writing?** The CGB pictures match the last position checked on page A and an earlier sprite’s tile on page B. The GBA pictures match the DMA data throughout both pages below CTRL.

Run `oam_dma_obj_fetch_latch_verify-v1-cgbBCD-agb.gbc`. Check **TIME PASS** and both pictures. Press **Right** for B. The serial line is `PASS TIME TAG` or `FAIL TIME TAG`. It checks only the counts, which are identical on all four consoles.

| Console | TAG A | TAG B |
| --- | --- | --- |
| CGB B, C or D | ![Left mark has two outer strokes below CTRL](reference/verify-tag-cgb-a.png) | ![Left mark splits at 118 and both split at 122](reference/verify-tag-cgb-b.png) |
| GBA | ![Two solid short marks below CTRL](reference/verify-tag-gba-a.png) | ![Two solid short marks below CTRL plus a separate sprite on the far left](reference/verify-tag-gba-b.png) |

The photos of `oam_dma_obj_fetch_latch_measure-v1-cgb-agb.gbc` show `0505` on A and `0707` on B. Both lines of each repeated trial agree. **L** is long, **S** short and solid, **D** split and **E** two strokes at the outer edges of one sprite. The table omits the separate sprite at the far left of B.

| Page | CTRL | 118 | 122 | 126 | 130 | 134 | GAME |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CGB, A | LL | ES | ES | ES | ES | ES | ES |
| CGB, B | LL | DS | DD | SS | SS | SS | SS |
| GBA, A and B | LL | SS | SS | SS | SS | SS | SS |

We [reconstructed the pictures](../../../tools/check_dma_screen.py) from the photographed shapes, the tile masks and the verifier font. [Photo IDs, measurement hash and emulator results](../../../dev/#tag-01)

Look at the pair just left of the numbers. On A, the final slot checked during sprite selection contains `B0 40`. On B, a third sprite near the far left gets fetched before the pair. Its X position changes to shift the later fetches relative to DMA.

| Eight pixels, # is black | Possible source |
| --- | --- |
| `.######.` | Selected sprite, as in CTRL |
| `..####..` | Word at the DMA destination, `A0 09` |
| `##....##` | Last position checked, tile B0 with vertical flip |
| `...##...` | Tile B0 without vertical flip |
| `.##..##.` | Earlier sprite on B, tile 22 hex with vertical flip |
| `#......#` | Tile zero |
| `########` | Other tile |

These shapes identify candidate tile rows. They cannot recover every attribute bit. [TAG source](tag.asm)

## Timing and automation

On line 129 each sweep samples STAT once per frame at 16 offsets four dots apart. The measurement title counts mode 3 reads for CTRL and the transfer at 126 in hex. **ERR** means the sweep did not start in mode 3, end in HBlank or make a single transition.

Each ROM sends one ASCII line ending in LF. The measurement lines start with `BUS 01`, `MAP 01` or `TAG 01` followed by five hex bytes. For example, `BUS 01 00 05 05 05 05` reports no error, then A control, A transfer, B control and B transfer.

Allow 15 seconds for the line and `C200=A5`. A timeout is incomplete. The five bytes are at `C201–C205` in all builds. Page `C206` is 0 for A or 1 for B. Wait two displayed frames, capture A, hold Right for three frames, release for three and capture B.

[Timing code](main.asm) · [Display](display.asm) · [Measurement decoder](check_capture.py)
