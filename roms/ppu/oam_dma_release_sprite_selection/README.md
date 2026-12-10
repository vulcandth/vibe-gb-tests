# OAM DMA release and sprite selection

[Download SLOT 01](../../../dist/oam_dma_release_sprite_selection_measure-v1-cgb-agb.gbc). This standalone, 32 KiB CGB-mode cartridge measures whether a particular sprite affects drawing just as OAM DMA ends. It recreates the three transfer timings where Pokémon Gold draws extra sprite pixels in vibeEmu compared with SameBoy. The earlier EDGE 01 cartridge measures aggregate timing with ten sprites. This cartridge varies one sprite at a time. [Gold frame investigation](https://github.com/vulcandth/vibeEmu/issues/471#issuecomment-7572718334)

## On a console

Cold boot the cartridge, wait for **RUNNING** to finish, and photograph **SLOT 01** with its A, B and C lines. No buttons or link cable are needed. Record which console and revision produced each photo. A single summary photo per console is sufficient for either illustrated result. If your codes differ, or **CHECK** appears, please also photograph the six detail pages using Right. Left goes back. The seventh press returns to the summary.

Each letter identifies a Gold frame. **Y** means that enabling the target sprite kept the LCD in drawing mode at a calibrated instant when the hidden-sprite trial had already reached HBlank. **N** means both trials had reached HBlank. The four hex digits summarize the entire sweep for that scene. **X** means the hidden-sprite control also responded at the center point, or calibration failed. **CHECK** flags a calibration or timing-window fault. Preserve unusual results.

| vibeEmu prediction | SameBoy prediction |
| --- | --- |
| ![SLOT 01 with A, B and C all reading Y 4F49](reference/vibe.png) | ![SLOT 01 with A, B and C all reading N 0F66](reference/sameboy.png) |

## Retail measurements

The same MBC3000 ran SLOT 01 v1 on four retail consoles. The GBA summary was photographed. The tester reported the matching summary on each CGB, with revisions previously identified using which.gb.

| Console | Scene A | Scene B | Scene C |
| --- | --- | --- | --- |
| CGB B | Y 4F49 | Y 4F49 | Y 4F49 |
| CGB C | Y 4F49 | Y 4F49 | Y 4F49 |
| CGB D | Y 4F49 | Y 4F49 | Y 4F49 |
| GBA (which.gb CPU AGB 0/A/A E group) | Y 4F49 | Y 4F49 | Y 4F49 |

The center indicators and scene checksums match vibeEmu on all four units. The evidence consists of the summary readings. The individual phase masks and strobe indices in the emulator transcripts were not collected from the consoles. These measurements support selecting the isolated sprite at each of the three Gold launch timings.

## Verification cartridge

[Download the SLOT 01 verifier for CGB B/C/D and GBA](../../../dist/oam_dma_release_sprite_selection_verify-v1-cgbBCD-agb.gbc). Cold boot and wait for the verdict. It runs the same calibration and 180 overlap trials as the measurement cartridge. A pass requires valid calibration, the center result Y in each of A/B/C, and each scene's measured CRC `4F49`. The individual strobe indices and mask bytes are available for inspection. Acceptance uses the summary values collected on the consoles.

The internal link clock sends exactly one ASCII line, `PASS SLOT` or `FAIL SLOT`, followed by LF. The LCD then displays that verdict and the three actual scene results. C200 becomes A5 once the display is prepared. Allow a complete frame for screenshot comparison. The verification display stays on its result. Use the measurement ROM for the six detail pages and the full serial transcript.

| Retail-profile pass | Example failure (SameBoy 1.0.2) |
| --- | --- |
| ![PASS SLOT with all three scenes Y 4F49](reference/verify-pass.png) | ![FAIL SLOT with all three scenes N 0F66](reference/verify-fail.png) |

## Comparison with the Game Boy Player recording

The recording shows the sprite in all three Gold scenes. An earlier comparison picked the next video frame in each case, where the disputed positions show background. To align each scene independently, we excluded the upper 16 LCD rows and used only positions whose colors changed between the target sample and an immediate neighbor. We tried eleven video frames, then ran the reverse comparison against eleven game samples. Both searches selected the pairs below. The recording later shows game sample 602,536 across two video frames (722,603 and 722,604), so a single fixed offset does not describe the entire sequence. [Console recording around the three scenes](https://www.youtube.com/watch?v=Nj45jxkjSYs&t=12041s)

| Movie sample | Video frame (zero-based, 60 fps) | Independent alignment pixels | Disputed pixels closer to vibeEmu |
| ---: | ---: | ---: | ---: |
| 602,512 | 722,579 | 741 | 8 of 8 |
| 602,533 | 722,600 | 236 | 4 of 4 |
| 602,534 | 722,601 | 244 | 3 of 3 |

![The Game Boy Player shows the green, orange and dark sprite pixels that vibeEmu draws in the three samples.](reference/gold-slot-alignment.png)

The plotted recording colors use the median from the central 4×4 video pixels of each 6×6 game pixel in the 1080p recording. The emulator colors use uncorrected RGB555. Compression and color conversion affect exact RGB values. The retail measurements independently support the same sprite-selection behavior.

## Timing and controls

Coordinates and OAM slots are zero-based. Center launch is the instant immediately after the HRAM write to FF46, expressed in normal-speed LCD dots from the start of the indicated line, as traced in vibeEmu. Each scene tests five launch times centered on Gold's observed write, at offsets −8, −4, 0, +4 and +8 dots.

| Scene | Movie sample | Launch LY / dot | Target LCD row | Slots tested | Center sprite Y/X (hex) |
| --- | ---: | --- | ---: | --- | --- |
| A | 602,512 | 153 / 282 | 1 | 6, **7**, 8 | 0D / 4E |
| B | 602,533 | 152 / 274 | 0 | 2, **3**, 4 | 0E / 12 |
| C | 602,534 | 153 / 274 | 1 | 2, **3**, 4 | 0C / 0B |

A coincidence interrupt establishes the launch phase. Code at FF80 loads C3, writes FF46 at FF82 and waits in HRAM with the same instruction sequence as Gold. The DMA source is always C300. During acquisition the LCD uses Gold's LCDC value E3, zero scrolling, WX=7 and WY=144. Each overlap trial first restores an all-hidden OAM list. The new list has one solid eight-pixel sprite at the selected slot. A paired trial sets only its Y coordinate to zero. All other sprites have off-screen Y. A second sweep changes the final two source bytes from 00 00 to 10 60, a potential alternate Y/X pair at a different X. These are the tile and flags of hidden slot 39 when read normally.

The CPU cannot read back emitted sprite pixels. It samples STAT once per trial instead. For each scene, the cartridge first measures 16 sample times, four dots apart, with one sprite preloaded and with it hidden. During calibration the HRAM routine redirects its DMA write to scratch HRAM, preserving instruction timing. Both trials must start the sample window in mode 3 and finish in HBlank. At least one sample must distinguish the two. The first such strobe is used for all 60 overlap trials in that scene. Moving the DMA launch moves the following delay in the opposite direction, keeping the STAT strobe fixed. Mode 1 or 2 at a strobe raises **CHECK**.

This setup isolates sprite selection. It simplifies Gold's prior OAM contents and substitutes a solid tile for the game's graphics. A timing result on this ROM can distinguish the two measured emulator behaviors. The full game comparison remains a separate check.

## Detail pages, serial and WRAM

Right cycles through A, B and C, with TAIL 0 followed by TAIL 1 in each scene. The B, A and N detail lines mean **before**, **at** and **next** relative to the disputed slot. Each line has a hex mask with the target hidden, followed by a mask with it placed. Bit 0 is the earliest launch, bit 2 the Gold launch and bit 4 the latest. A set bit means STAT still reported mode 3. For example, placed mask 07 responds in the first three phases, and 03 responds in the first two.

The internal link clock sends an ASCII header `SLOT 01 fault calA calB calC` and six newline-terminated mask lines, one per detail page. Each line contains the six bytes shown on that page in display order. The summary checksum is CRC-16/CCITT-FALSE over the 12 mask bytes for one scene, TAIL 0 first. Debuggers can read C200 for completion (A5), C201 for the fault byte, C202–C204 for the three strobe indices and C205–C228 for the 36 masks. The [decoder](check_capture.py) prints the large-screen verdict from serial and can cross-check a RAM dump.

## Emulator validation

| Tested core and settings | Center in A / B / C | Scene checksums |
| --- | --- | --- |
| vibeEmu, CGB 0/A/B/C/D/E, AGB0, AGB | Y / Y / Y | 4F49 on all three |
| SameBoy 1.0.2, CGB 0/A/B/C/D/E, AGB-A, Game Boy Player A | N / N / N | 0F66 on all three |

All 16 cold boots selected strobe 0C in each scene and completed without a fault. At the two neighbor slots both cores returned placed masks 03 and 07. At the center slot vibeEmu returned 07 and SameBoy returned 03. Changing the final source word gave the same masks in these runs. The full serial transcripts are included for [vibeEmu](reference/vibe.serial) and [SameBoy](reference/sameboy.serial).

In separate AGB runs, each core's framebuffer at the target coordinates was checked directly during all 180 overlap trials. All eight target pixels were black when the corresponding mode-3 bit was set and white when it was clear. The summary and all six detail pages were also checked against the raw measurements. These checks validate the timing proxy for the two emulator profiles. For a negative control, suppressing the test sprite in a scratch build produced CHECK and three X readings.

To reproduce the SameBoy capture, build the suite and compile the [headless driver](../../../tools/run_sameboy.c) against SameBoy 1.0.2. Using the numeric AGB-A model ID and a matching boot ROM:

```sh
rom=dist/oam_dma_release_sprite_selection_measure-v1-cgb-agb.gbc
survey 519 "$rom" "$AGB_BOOT_ROM" slot
python3 roms/ppu/oam_dma_release_sprite_selection/check_capture.py slot.serial --ram slot.bin
```
