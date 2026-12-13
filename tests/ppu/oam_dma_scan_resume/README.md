# SCAN 01 · When does sprite selection resume?

Run `oam_dma_scan_resume_verify-v1-cgbBCD-agb.gbc`. Check **TIME PASS** and the picture. Only the **right** dash appears beside the title and on both lines at 302.

![SCAN pass picture](reference/verify-scan.png)

| Rows | Count | Dashes on CGB B/C/D and GBA |
| --- | --- | --- |
| CTRL, 294, 298 | `0D` | Both |
| 302 | `0A` | Right only |
| 306, 310 | `07` | Neither |

The ROM sends `PASS TIME SCAN` if all six counts match and each sweep crosses into HBlank exactly once. Otherwise it sends `FAIL TIME SCAN`. Wait up to 10 seconds for the LF-terminated line and `C200=A5`, then compare the LCD after three displayed frames. [Console photos and reference images](../../../dev/dma_triplet/#console-results)

## Measure

Run `oam_dma_scan_resume_measure-v1-cgb-agb.gbc` or use the second page of the [three-test cart](../../../dev/dma_triplet/). Photograph the whole screen. Look for **two, one or no dashes at 302**. If only one appears, record which side. Include the small area left of the title.

The PPU checks OAM slots in order to decide which sprites to draw. This test ends DMA near slots 16 and 17. Both lists contain the same two sprites. Only the transfer time changes, so an old copy and a new copy describe the same image.

CTRL has no overlapping DMA. The numbers give the launch time in decimal dots two lines before selection. At 302, the transfer starts on line 17 and ends near the middle of the scan on line 19. Later launches leave fewer slots available.

The right column counts mode 3 samples on line 19. Beside each label the test repeats that case on two lines. The mark beside the title is a separate run of 302 on the original line 19. The timing can reveal a fetch even when the pixels are blank.

[Source](main.asm) · [Silver replay, emulator predictions and serial format](../../../dev/dma_triplet/)
