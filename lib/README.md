# Shared RGBDS routines

Include the files you need in a ROM section. The caller supplies a writable stack. Register names below describe inputs on entry and changes on return.

## [Serial](serial.asm)

| Routine | Input | Output |
| --- | --- | --- |
| `SendByte` | Byte in A | Sends one byte and waits for the transfer to finish. |
| `SendHex` | Byte in A | Sends two uppercase ASCII hex digits, high nibble first. |

Both use the normal internal link clock, change AF and preserve BC, DE and HL. Neither adds a newline. Send `$0A` explicitly to end a line.

## [Checksum](crc16.asm)

`CRC16` reads B bytes from HL and advances HL past them. Use counts 1–255. An initial B of zero processes 256 bytes. DE returns the checksum with the high byte in D. AF and BC are overwritten.

The tests use CRC-16/CCITT-FALSE with initial value `$FFFF`, polynomial `$1021`, most significant bit first and no final XOR.

## [Text](text.asm)

Load [the generated font](../tools/font.py) at tile index zero. HL points to the top-left cell in a 32-tile-wide map. Each character occupies 2 × 2 tiles. Leave space for both rows and write only while VRAM is accessible. The routines do not wrap or clip text.

| Routine | Input | On return |
| --- | --- | --- |
| `Text` | DE points to a zero-terminated ASCII string | DE points at the terminator. HL advances two cells per character. |
| `Glyph` | ASCII character in A | HL advances two cells. |
| `Nibble` | Low four bits of A | HL advances two cells. |
| `HexByte` | Byte in A | HL advances four cells. |

Use space, digits or uppercase A–Z. The hex routines render uppercase digits. All four change AF and preserve BC. Only `Text` advances DE.

## [OAM DMA timing trials](dma_trials.asm)

The [three-test cart](../dev/dma_triplet/measure.asm) and its standalone measurements use the same runner. Define `PAGES` before including the runner and provide a `Tests` table of descriptor pointers. Each descriptor supplies a title, six labels, setup and display routines, a target line, WY and the choice of early or late STAT read. See [SCAN](../tests/ppu/oam_dma_scan_resume/main.asm) for an example.

The runner owns the entry point, STAT interrupt, HRAM transfer routine, reports at `C200` and sprite lists at `C300` and `C400`. Each case sweeps the HBlank boundary before the live display runs. The first case keeps the same instruction timing but redirects the DMA write to scratch HRAM.
