# Sprite selection as OAM DMA ends

Can the PPU still select one sprite as the transfer to sprite memory finishes? We test three timings from [Pokémon Gold](https://github.com/vulcandth/vibeEmu/issues/471#issuecomment-7572718334). Each trial runs twice, once with the sprite visible and once with it hidden. If the visible sprite delays HBlank, the PPU spent time drawing it.

## Verification

Expect **PASS SLOT** and three rows of **Y 4F49**. Each letter identifies a scene. Y means the sprite delayed HBlank at the game's timing. The checksum covers nearby timings and slots. A pass requires valid calibration and all three matching results.

The internal link clock sends exactly one ASCII line, `PASS SLOT` or `FAIL SLOT`, followed by LF. The LCD then displays that verdict and the three actual scene results. C200 becomes A5 once the display is prepared. Allow a complete frame for screenshot comparison. The verification display stays on its result. Use the measurement ROM for the six detail pages and the full serial transcript.

![Expected retail-profile pass](reference/verify-pass.png)

## Measurement

Record the **SLOT 01** summary. N means both trials reached HBlank. X means the hidden sprite also registered or calibration failed. If the results differ or **CHECK** appears, use Right to record all six detail pages. Left goes back.

## Retail measurements

The same MBC3000 ran SLOT 01 v1 on four retail consoles. The GBA summary was photographed. The tester reported the matching summary on each CGB, with revisions previously identified using which.gb.

| Console | Scene A | Scene B | Scene C |
| --- | --- | --- | --- |
| CGB B | Y 4F49 | Y 4F49 | Y 4F49 |
| CGB C | Y 4F49 | Y 4F49 | Y 4F49 |
| CGB D | Y 4F49 | Y 4F49 | Y 4F49 |
| GBA (which.gb CPU AGB 0/A/A E group) | Y 4F49 | Y 4F49 | Y 4F49 |

The center indicators and scene checksums match vibeEmu on all four units. The evidence consists of the summary readings. The individual phase masks and strobe indices in the emulator transcripts were not collected from the consoles. These measurements support selecting the isolated sprite at each of the three Gold launch timings.

[How we matched these scenes to Game Boy Player footage](../../../dev/#comparison-with-the-game-boy-player-recording)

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

To reproduce the capture, [build the driver](../../../dev/#reproduce-the-current-cartridges) and run

```sh
rom=build/oam_dma_release_sprite_selection_measure-v1-cgb-agb.gbc
build/run-test 519 "$rom" "$AGB_BOOT_ROM" slot
python3 tests/ppu/oam_dma_release_sprite_selection/check_capture.py slot.serial --ram slot.bin
```
