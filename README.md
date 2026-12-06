# Game Boy hardware tests

Small RGBDS test cartridges for measuring what retail consoles do. The first cartridge, **OAM DMA Survey 01**, measures what happens when the LCD tries to draw sprites while the CPU transfers a new sprite list. It runs in Game Boy Color mode on a Game Boy Color or Game Boy Advance.

## Run on a console

1. Flash **[oam-dma-survey-v1.gbc](dist/oam-dma-survey-v1.gbc)** to the MBC3000 using the profile you normally use for that cart. Enable verify-after-write if your programmer supports it. The image is 32 KiB, uses the two fixed ROM banks, and requires no save RAM, RTC or Pokémon ROM. [Image checksum](dist/SHA256SUMS)
2. Cold boot the GBC. After the logo, leave it on **RUNNING** for about seven seconds. The final **DMA 01** screen stays up indefinitely. Photograph the screen or copy the four characters beside each of **SCAN**, **NEXT**, and **TOP**, including leading zeroes.
3. Power off, move the same cartridge to the GBA, and repeat. Label the photos with the console used. If either screen says **CHECK**, photograph it with its flag and control values. If it stays on **RUNNING** for 30 seconds, report that and which console it happened on.

The three readings appear in black on white. The IPS panel and an original reflective display can supply the same evidence. One flash covers both consoles. Console model numbers are helpful if convenient.

| Console | SCAN | NEXT | TOP |
| --- | --- | --- | --- |
| Game Boy Color | | | |
| Game Boy Advance | | | |

After **DMA 01**, press Right for the first **POINT**. Right and Left step through all 24 points (hexadecimal 00–17), and B returns to the summary. Each point shows the three underlying measurements. A summary photo is enough for an initial report.

## What the readings mean

Each reading summarizes 24 different start times for the sprite-memory transfer. **SCAN** moves the start across the sprite search for an ordinary scanline. **NEXT** starts earlier, while drawing the previous line, and measures the following line. **TOP** moves the start across the frame boundary and measures the first visible line after rendering a known sprite list on the preceding frame’s last visible line.

The ROM times the LCD controller’s transition from pixel transfer to horizontal blanking. Fetching sprites can delay that transition, giving the CPU a way to measure activity that would otherwise appear as a fleeting handful of pixels. A hardware result can support or challenge a timing model. The game’s precise sprite colors, individual pixels, and the internal reason for a timing difference require separate evidence. The motivation was the top-edge and following-line discrepancies in Pokémon Gold. [vibeEmu investigation](https://github.com/vulcandth/vibeEmu/pull/470)

## Build and validate

From a clean checkout, run the following with RGBDS 1.0.4, Make and Python 3. The release check also uses `cmp` and `sha256sum`.

```sh
make
make verify-release
```

The build produces `build/oam-dma-survey.gbc`, a linker map and a debugger symbol file. The release check compares the rebuilt image byte for byte with the flashable copy, checks the cartridge header and verifies both Game Boy checksums. The font generator uses Python’s standard library. [Assembly sources](src/) · [RGBDS](https://rgbds.gbdev.io/) · [Measurement protocol](docs/protocol.md) · [Emulator results and reproduction](docs/validation.md)
