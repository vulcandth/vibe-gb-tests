# OAM DMA sprite fetch and HBlank timing protocol

The ROM runs at normal CPU speed, with the window disabled, sprites set to 8×8, both scroll registers zero, and the LCD running throughout the measurement. One normal-speed CPU machine cycle (M-cycle) is four LCD dots. The cartridge uses the CGB's separate cartridge and work-RAM buses. While DMA reads work RAM, instructions come from cartridge ROM, samples and the interrupt stack use high RAM, and the timing input is the STAT register. [OAM DMA on Game Boy Color](https://gbdev.io/pandocs/OAM_DMA_Transfer.html)

Each trial restores 160 bytes of old sprite data from a 256-byte-aligned page in work RAM during VBlank. The CPU waits in HALT for an LY=LYC interrupt with other interrupt sources masked. A one-instruction vector jumps to a straight-line routine. Each additional NOP moves the DMA write by one M-cycle. A compensating post-write delay keeps the measurement at the same time in the target line. The transfer uses another aligned page containing a different synthetic sprite list.

| Case | LYC interrupt | NOPs before DMA instruction at point p (0–23) | Target and old sprite layout |
| --- | --- | --- | --- |
| SCAN | Line 39 | 100 + p | Line 40. Alternating entries are eligible on this line. |
| NEXT | Line 39 | 18 + 2p | Line 40. Five sprites span lines 39 and 40. DMA starts during rendering on line 39. |
| TOP | Line 152 | 114 + 100 + p | Line 0. Entries alternate between sprites for line 0 and sprites for line 143. An extra frame after restoration ensures the PPU has rendered line 143 with this list. |

The table counts delay instructions from entry to the selected routine. Interrupt latency, the vector jump and the register-write instruction also take time. SCAN and TOP sweep corresponding offsets around the beginning of their target lines. Exact OAM byte patterns are in `SeedScene`. [Scene setup](main.asm) · [Timing schedules](probes.asm)

For each launch time the interrupt handler reads STAT 12 times, every four M-cycles. It repeats the trial four times, delaying the first sample by 0, 1, 2 or 3 M-cycles. It sums the number of leading mode-3 samples in those four trials. The result represents the position of the mode-3-to-0 boundary within the sampling window, in M-cycle increments. This indirect measurement has four-dot resolution. It cannot uniquely determine which OAM word supplied a particular pixel. Calibration uses the ordinary-line schedule with the measured transfer disabled. One list has zero eligible sprites, the other has 40 eligible entries (hardware selects at most ten).

The 24 ordered bytes per group are summarized with CRC-16/CCITT-FALSE (initial FFFF, polynomial 1021, MSB first, no final XOR). A different CRC proves different measured inputs. Equal CRCs can collide. Use the raw points when investigating an unfamiliar result. Record the image SHA-256 and console model alongside physical results.

## Report layout

| Address | Contents |
| --- | --- |
| C200 | A5 when the report is complete and the result screen is enabled |
| C201 | 00 for valid controls, 01 for a sample window that failed to bracket HBlank, 02 if the loaded control did not exceed the empty control (takes precedence) |
| C202–C203 | Empty and loaded control measurements |
| C204–C21B | SCAN points 00–17 |
| C21C–C233 | NEXT points 00–17 |
| C234–C24B | TOP points 00–17 |
| C251–C256 | Three CRCs, high byte first |
| C257 | Display page, 0 for summary or 1–24 for a raw point |

A valid trial sees at least one mode-3 sample and then a mode-0 sample. An early or late measurement or a different mode before HBlank raises the fault flag. A bad control suppresses the normal signature screen. The measurement build reports observations. The verification build checks valid observations against the selected retail hardware profile. Display code runs outside the measured interval. [Result screen and CRC](display.asm)

Both builds preserve the original RAM report addresses. At C259, 00 selects the CGB profile and 01 the GBA profile. In the verification build only, at C25A zero means pass and any nonzero byte means fail once C200 reads A5. The ROM computes this verdict after the last probe. The serial transfer finishes before it enables the summary and writes A5. [Verdict and link protocol](README.md#serial-and-automated-use)
