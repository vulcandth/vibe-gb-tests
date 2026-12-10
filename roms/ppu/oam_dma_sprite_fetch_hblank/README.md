# OAM DMA sprite fetch and HBlank timing

This 32 KiB ROM measures how long the LCD spends drawing a line when a transfer to sprite memory (OAM DMA) overlaps sprite selection or drawing. SCAN sweeps the transfer across sprite selection on line 40. NEXT starts the transfer during drawing on line 39 and measures line 40. TOP measures line 0 after drawing a known sprite list on line 143 of the previous frame. The three hexadecimal values are CRCs over 24 launch times per experiment. [Measurement protocol and RAM layout](protocol.md)

## Choose a cartridge

| Role | Image | Use |
| --- | --- | --- |
| Measure | [oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc](../../../dist/oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc) | Collect new observations on CGB or GBA, including uncharacterized revisions. Sends the three CRCs and all 24 raw points over serial. Right/Left browse the points on screen and B returns to the summary. |
| Verify | [oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc](../../../dist/oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc) | Check a CGB B/C/D or a GBA against the measured hardware profile. Sends one verdict line and stays on the summary or calibration diagnostic. |

Flash the chosen 32 KiB ROM and cold boot in CGB mode. Allow about seven seconds after the logo, and slightly longer for the measurement cartridge to transmit the raw points. Both images use fixed ROM banks and require no save RAM or clock. The cartridge headers identify them as `DMA HBL MEASURE` and `DMA HBL VERIFY`. Report the filename, revision and displayed values, including leading zeroes. [Image checksums](../../../dist/SHA256SUMS)

![Measurement summary](tests/reference/measure-summary.png) ![Measurement point](tests/reference/measure-point.png)

The physical results below came from the [original measurement image](https://github.com/vulcandth/vibe-gb-tests/tree/03c76a51dd7905b93dce416d223f69c9b21cb012/dist), previously named OAM DMA Survey 01. V3 uses the same scene and timed probe instructions in both products. The [earlier releases](https://github.com/vulcandth/vibe-gb-tests/tree/03c76a51dd7905b93dce416d223f69c9b21cb012) remain reproducible.

| Physical console identified with which.gb | SCAN | NEXT | TOP | Evidence |
| --- | --- | --- | --- | --- |
| CGB B | 07C8 | 3C53 | 5659 | Reported summary |
| CGB C | 07C8 | 3C53 | 5659 | Summary and [all 24 photographed points](tests/reference/cgb-c-hardware.tsv) |
| CGB D | 07C8 | 3C53 | 5659 | Reported summary |
| GBA, CPU AGB 0/A/A E identification group | 07C8 | AAC4 | 5659 | Reported summary and photographs of points 02 and 08 |

At point 02 the GBA displayed SCAN/NEXT/TOP of 17/18/18 and CGB C displayed 17/08/18. At point 08 the GBA displayed 10/08/10 and CGB C displayed 10/18/10. All values are hexadecimal. The GBA identification groups several revisions. CGB 0, A, E and other GBA revisions still need individual physical measurements. The probe measures a timing boundary with four-dot resolution. Identifying the exact sprite pixels in a game requires additional evidence.

## Expected screens

The verification cartridge selects the CGB or GBA profile from bit 0 of register B at retail cartridge entry. A pass requires valid controls and all three matching CRCs. A failure on an unmeasured revision is worth reporting. The ROM does not distinguish revisions within a family.

| Profile | Pass | Example mismatch |
| --- | --- | --- |
| CGB | ![CGB pass](tests/reference/verify-pass-cgb.png) | ![CGB mismatch](tests/reference/verify-fail-cgb.png) |
| GBA | ![GBA pass](tests/reference/verify-pass-gba.png) | ![GBA mismatch](tests/reference/verify-fail-gba.png) |

The pass examples are vibeEmu captures reproducing the retail measurements. The mismatch examples are SameBoy 1.0.2 captures. Each shows the CRCs the emulator actually produced. A calibration failure instead shows the FAIL heading, FLAG, EMPTY and FULL. Examples of all three outcomes were checked against an independent renderer. [Calibration failure screen](tests/reference/verify-fail-calibration.png)

## Serial and automated use

After measuring, the verification cartridge sends one ASCII line with the normal internal link clock. The fields are verdict, hardware profile, SCAN, NEXT, TOP and calibration flag, separated by single spaces and terminated by LF. The ROM works with an unplugged link port. The verdict is transmitted once.

```text
PASS CGB 07C8 3C53 5659 00
PASS GBA 07C8 AAC4 5659 00
FAIL CGB 5F7D AAC4 FDBA 00
```

Flag 00 indicates valid calibration. Flag 01 means a sample window failed to bracket HBlank. Flag 02 means the loaded control did not exceed the empty control. CRCs are emitted even on a calibration failure and should then be treated as diagnostic. Debuggers can also read the report at C200. The measurement cartridge sends `MEASURE CGB` or `MEASURE GBA` followed by the same CRCs and flag. The next 24 lines each contain four two-digit hex fields giving point index, SCAN, NEXT and TOP. Both the summary and point lines end with LF. For example, the first point on the photographed CGB C is `00 17 08 18`. The measurement cartridge contains no pass table. Its screen shows CHECK on invalid calibration.

[Emulator comparisons and reproduction commands](validation.md) · [Timing assembly](probes.asm) · [Hardware issues for the frame boundary](https://github.com/vulcandth/vibeEmu/issues/471) and [following scanline](https://github.com/vulcandth/vibeEmu/issues/472)
