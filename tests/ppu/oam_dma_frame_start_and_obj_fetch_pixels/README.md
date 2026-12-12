# OAM DMA at frame start and during sprite fetch

This test asks two questions. Does a transfer across the frame boundary change when drawing ends on the first two lines? Which sprites appear when a transfer starts during drawing? CGB B/C/D and GBA gave the same timing readings but drew different sprites.

## Verification

The ROM runs the timing test and then repeats the sprite test. **Check both the footer and the dashes.** Expect **TIME PASS** and ten columns on CGB B/C/D. On GBA the sixth and tenth columns are missing. The pictures combine the ROM font with the pattern seen in the photos.

The timing check requires both row checksums to be 4A4A, the empty and loaded controls to read 08 and 1C, and the calibration flag to be zero.

| Expected CGB B/C/D | Expected GBA |
| --- | --- |
| ![TIME PASS, ten columns](reference/verify-pass-cgb.png) | ![TIME PASS, eight columns](reference/verify-pass-gba.png) |

The verifier transmits one LF-terminated line after the sweep, for example `PASS TIME CGB 4A4A 4A4A 081C 00` or `FAIL TIME GBA 3037 3037 081C 00`. The final five fields give the boot family, row fingerprints, control pair and calibration flag. The CPU cannot read the displayed sprite pixels. Automation should check **both** the serial timing verdict and a completed framebuffer from the WORD DMA loop. C300 becomes A5 at loop entry. Allow two full displayed frames to settle. The WRAM curves and addresses below remain available. Use the measurement image for serial phase data and interactive pages.

## Measurement

Photograph **EDGE 01** after the sweep. If it says **CHECK**, include the controls. Press Right three times for **WORD DMA** and photograph all twelve rows of dashes. Press Right again for **WORD CTRL**, which should have ten columns. The control helps distinguish a missing sprite from glare or cropping.

![Expected timing summary](reference/summary-4a4a.png)

| WORD DMA, ten columns | WORD DMA, columns 6 and 10 absent | WORD CTRL |
| --- | --- | --- |
| ![Ten dashed columns](reference/word-ten.png) | ![Wide gap after the fifth column and empty last column](reference/word-eight.png) | ![Reference showing ten columns](reference/word-control.png) |

## Retail measurements

The same 32 KiB v1 measurement image ran from an MBC3000 on all four consoles. Its SHA-256 is `13925bac3b455421fb451d7532cb95d4e6c2adbfa443c9485f37cbebec67e8e7`. Each console was identified with which.gb. Each observation below comes from one EDGE 01 photo and one WORD DMA photo, with columns numbered from the left. The individual phase readings were not captured on hardware.

| Console | ROW0 | ROW1 | CTRL | Visible WORD DMA columns | Source photo numbers (summary / pattern) |
| --- | --- | --- | --- | --- | --- |
| CGB B | 4A4A | 4A4A | 081C | 1–10 | 1000009647 / 1000009648 |
| CGB C | 4A4A | 4A4A | 081C | 1–10 | 1000009643 / 1000009644 |
| CGB D | 4A4A | 4A4A | 081C | 1–10 | 1000009645 / 1000009646 |
| GBA, CPU AGB 0/A/A E identification group | 4A4A | 4A4A | 081C | 1–5, 7–9 | 1000009649 / 1000009650 |

CGB 0, A, E and individually identified Advance revisions remain open for measurement. The GBA produced the same timing fingerprints as the three CGBs and a visibly different sprite pattern.

## What each experiment measures

**ROW0 and ROW1.** The last visible line of the preceding frame can draw ten sprites from an old OAM list. A WRAM-to-OAM DMA transfer replaces them with ten sprites at the top of the next frame. A STAT coincidence interrupt on line 152 or 153 launches the transfer. The ROM varies the launch by one CPU machine cycle over 16 phases. For each phase, four trials sample STAT at staggered times to locate the transition from drawing (mode 3) to HBlank (mode 0) on visible row 0 or row 1. The raw reading is the sum of mode-3 sample counts across the four trials. A larger reading means drawing ended later. The values displayed on the summary are CRC-16/CCITT-FALSE fingerprints of the two 16-byte curves. The controls time the same sample sequence with zero and ten eligible sprites and no overlapping DMA.

From the summary, Right once displays ROW0, twice displays ROW1. Up and Down change phase (00–0F). A toggles a reference with all ten sprites loaded before rendering. A solid horizontal guide sits below the top two rows. TIME is the stored timing reading. The pixels above the guide are a live repeat of that phase. Left and Right wrap around all five pages.

**WORD DMA and WORD CTRL.** Ten sprites are placed at fixed horizontal positions before the LCD searches OAM. A second transfer starts during drawing on the target line. Its source repeats the same tile and flag bytes. The competing interpretations of which OAM word supplies tile and flags produce different visible columns. The control runs the same instruction sequence, substituting a write to scratch HRAM for the write to FF46. Both pages restore the original sprite list before each target line. The live target rows are 40, 46, …, 106. Only the LCD or an emulator framebuffer exposes the final sprite pixels. A timing fingerprint alone cannot recover them.

## Pre-hardware emulator results

Each listed model was booted separately with the corresponding CGB 0, CGB, AGB0 or AGB boot firmware. vibeEmu uses the reviewed core from PR 470 (0c4c208). SameBoy uses version 1.0.2. Its AGB and Game Boy Player modes both use the AGB-A profile.

| Emulator | Models run individually | ROW0 | ROW1 | CTRL | WORD DMA | WORD CTRL |
| --- | --- | --- | --- | --- | --- | --- |
| vibeEmu | CGB 0, A, B, C, D, E | 4A4A | 4A4A | 081C | All ten columns | All ten |
| vibeEmu | AGB0, AGB | 4A4A | 4A4A | 081C | Columns 6 and 10 absent | All ten |
| SameBoy | CGB 0, A, B, C, D, E | 3037 | 3037 | 081C | Columns 6 and 10 absent | All ten |
| SameBoy | AGB-A, Game Boy Player A | 3037 | 3037 | 081C | Columns 6 and 10 absent | All ten |

Phases 06 through 0A distinguish the emulators in both timing curves. For example, at phase 08, vibeEmu reports 11 hex and SameBoy reports 10 hex. On the ROW0 page at that phase, the emulators respectively draw five and four black bars on row 0. The [single-sprite test](../oam_dma_release_sprite_selection/) isolates the three disputed Pokémon Gold frames.

## Serial and debugger output

After the sweep, the internal link clock transmits an ASCII summary followed by 16 phase lines, separated by LF. The summary gives the test version, boot family, row fingerprints, concatenated control bytes, and fault flag. Each phase line gives the phase, ROW0 reading and ROW1 reading in hex. Flag 00 means both controls and sampling windows were valid. Flag 01 means the samples missed the drawing/HBlank boundary. Flag 02 means the loaded control failed to exceed the empty control. Preserve any fault along with the report.

```text
EDGE 01 CGB 4A4A 4A4A 081C 00
00 1C 1C
```

[Complete vibeEmu transcript](reference/vibe-cgb-c-serial.txt) · [Complete SameBoy transcript](reference/same-cgb-c-serial.txt)

| WRAM | Content |
| --- | --- |
| C300 | A5 when the report and summary screen are ready |
| C301, C302, C303 | Fault, empty control, loaded control |
| C304–C313, C314–C323 | Two 16-byte phase curves in ascending order |
| C324–C327 | ROW0 and ROW1 CRCs, most significant byte first |
| C328, C329, C32A | Display page (0–4), selected phase and reference toggle |

The high-contrast WORD pages repeat live. They never emit an inferred pixel verdict over the link. To validate a debugger dump, use the suite's [headless driver build instructions](../../../dev/#reproduce-the-current-cartridges) and select the report base for this cartridge.

```sh
rom=build/oam_dma_frame_start_and_obj_fetch_pixels_measure-v1-cgb-agb.gbc
GB_REPORT_BASE=c300 build/run-test 515 "$rom" "$CGB_BOOT" build/edge-control L
python3 tests/ppu/oam_dma_frame_start_and_obj_fetch_pixels/check_capture.py build/edge-control CGB 4
```

The checker recomputes both CRCs, checks every outgoing byte and validates the ten-sprite pattern on all twelve target lines of the control page. For physical measurement, the serial stream records the complete timing curves and a photo records the sprite result.
