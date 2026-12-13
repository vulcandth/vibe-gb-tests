# HOLD 01 · Can the last sprite affect the next frame?

Run `oam_dma_vblank_obj_latch_verify-v1-cgbBCD-agb.gbc`. Check **TIME PASS** and the picture. Look for a short dash on the **very first scanline** at the left edge. CGB B, C, D and GBA all showed `16` beside 09, 0D and 10 and `06` beside CTRL, 08 and 11.

![HOLD pass picture with a small dash at the upper left](reference/verify-hold.png)

The ROM sends `PASS TIME HOLD` if all six counts match and each sweep crosses into HBlank exactly once. Otherwise it sends `FAIL TIME HOLD`. Wait up to 10 seconds for the LF-terminated line and `C200=A5`, then compare the LCD after three displayed frames. [Console photos and reference images](../../../dev/dma_triplet/#console-results)

## Measure

Run `oam_dma_vblank_obj_latch_measure-v1-cgb-agb.gbc` or use the third page of the [three-test cart](../../../dev/dma_triplet/). Photograph the readings and **the very top-left edge of the LCD**. The only live mark to look for is a small dash on the first scanline. If the bezel hides it, report that separately.

On the last visible line, the PPU fetches one transparent sprite. During VBlank the CPU starts a DMA transfer that clears the list. It is still running when the PPU looks for sprites on line 0. Could the previous tile number and flags now act as a Y and X position?

The rows change just that last tile number. As a Y coordinate, hex `09` through `10` would put an eight-pixel sprite across line 0. `08` and `11` fall just outside. Flags `09` would put its left edge at X=1. CTRL uses tile `0D` without overlapping DMA.

The right column counts mode 3 samples on line 0 for all six cases. The live picture repeats **only 0D** because there is just one first scanline. Compare the counts even if you see no dash. A timing change alone cannot establish which X coordinate was used.

[Source](main.asm) · [Crystal replay, emulator predictions and serial format](../../../dev/dma_triplet/)
