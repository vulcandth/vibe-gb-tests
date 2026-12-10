# OAM DMA Survey

This 32 KiB ROM measures how long the LCD spends drawing a line when a transfer to sprite memory (OAM DMA) overlaps sprite selection or drawing. SCAN sweeps the transfer across sprite selection on line 40. NEXT starts the transfer during drawing on line 39 and measures line 40. TOP measures line 0 after drawing a known sprite list on line 143 of the previous frame. The three hexadecimal values are CRCs over 24 launch times per experiment. [Measurement protocol and RAM layout](protocol.md)

## Run on a console

Flash the [v2 cartridge](../../dist/oam-dma-survey-v2.gbc) with your programmer's normal single-ROM profile. It uses fixed ROM banks and requires no save RAM or clock. Cold boot in CGB mode and allow about seven seconds after the logo. The large black-on-white result stays on screen. Right and Left step through points 00–17 and B returns to the summary. For a report, record the console revision, ROM version and full summary. If calibration fails, photograph the flag and both controls. The [v1 image](../../dist/oam-dma-survey-v1.gbc) used for the physical measurements displays DMA 01 and has identical probes. [Image checksums](../../dist/SHA256SUMS)

| Physical console identified with which.gb | SCAN | NEXT | TOP | Evidence |
| --- | --- | --- | --- | --- |
| CGB B | 07C8 | 3C53 | 5659 | Reported summary |
| CGB C | 07C8 | 3C53 | 5659 | Summary and [all 24 photographed points](tests/reference/cgb-c-hardware.tsv) |
| CGB D | 07C8 | 3C53 | 5659 | Reported summary |
| GBA, CPU AGB 0/A/A E identification group | 07C8 | AAC4 | 5659 | Reported summary and photographs of points 02 and 08 |

At point 02 the GBA displayed SCAN/NEXT/TOP of 17/18/18 and CGB C displayed 17/08/18. At point 08 the GBA displayed 10/08/10 and CGB C displayed 10/18/10. All values are hexadecimal. The GBA identification groups several revisions. CGB 0, A, E and other GBA revisions still need individual physical measurements. The probe measures a timing boundary with four-dot resolution. Identifying the exact sprite pixels in a game requires additional evidence.

## Expected screens

Version 2 selects the CGB or GBA profile from bit 0 of register B at retail cartridge entry. A pass requires valid controls and all three matching CRCs. A failure on an unmeasured revision is worth reporting. The ROM does not distinguish revisions within a family.

| Profile | Pass | Example mismatch |
| --- | --- | --- |
| CGB | ![CGB pass](tests/reference/v2-pass-cgb.png) | ![CGB mismatch](tests/reference/v2-fail-cgb.png) |
| GBA | ![GBA pass](tests/reference/v2-pass-gba.png) | ![GBA mismatch](tests/reference/v2-fail-gba.png) |

The pass examples are vibeEmu captures reproducing the retail measurements. The mismatch examples are SameBoy 1.0.2 captures. Each shows the CRCs the emulator actually produced. A calibration failure instead shows the FAIL heading, FLAG, EMPTY and FULL. Examples of all three outcomes were checked against an independent renderer. [Calibration failure screen](tests/reference/v2-fail-calibration.png)

## Serial and automated use

After measuring, v2 sends one ASCII line with the normal internal link clock. The fields are verdict, hardware profile, SCAN, NEXT, TOP and calibration flag, separated by single spaces and terminated by LF. The ROM works with an unplugged link port. Changing display pages leaves the transcript alone.

```text
PASS CGB 07C8 3C53 5659 00
PASS GBA 07C8 AAC4 5659 00
FAIL CGB 5F7D AAC4 FDBA 00
```

Flag 00 indicates valid calibration. Flag 01 means a sample window failed to bracket HBlank. Flag 02 means the loaded control did not exceed the empty control. CRCs are emitted even on a calibration failure and should then be treated as diagnostic. Debuggers can also read the report at C200. The original v1 image reports through LCD and RAM only.

[Emulator comparisons and reproduction commands](validation.md) · [Timing assembly](probes.asm) · [Hardware issues for the frame boundary](https://github.com/vulcandth/vibeEmu/issues/471) and [following scanline](https://github.com/vulcandth/vibeEmu/issues/472)
