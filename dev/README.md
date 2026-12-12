# Reproducing the measurements

See the [test list and comparison](../README.md) for current results. This page keeps the original runs, including predictions that differed from the consoles.

## Verifier comparison

We booted each verifier separately on the models listed in the [comparison](../README.md#emulator-comparison). The patched vibeEmu core was `e13b3f2`, SameBoy was 1.0.2 (`5b88346`), and Gambatte was `631fcd10d32d95a78dc4418fac168997ad33561a` from the BizHawk 2.5.2 replay. For Gambatte we recorded outgoing bytes when the core started each transfer. This checks what the ROM wrote. It does not test link timing.

| Test | vibeEmu with WX fix | SameBoy | Gambatte |
| --- | --- | --- | --- |
| HBlank, SCAN / NEXT / TOP | 07C8 / 3C53 / 5659 on CGB, NEXT AAC4 on GBA | 5F7D / AAC4 / FDBA | 9B3A / 3F1D / 9B3A |
| Frame start, ROW0 / ROW1 | 4A4A / 4A4A | 3037 / 3037 | 4A4A / 4A4A |
| WORD DMA | Ten columns on CGB, eight on GBA | Eight on both | No dashes |
| SLOT, each scene | Y 4F49 | N 0F66 | Y 4F49 |
| WX, all report PASS TIME WX | Four matching pictures | Extra 8 × 64 bar on EDGE 0E | Four matching pictures |

## Window measurement ROM

The final image has SHA-256 `01d7a51ea40d80f66ac3d0f1874742619a2e079338d235252955d86c77834360`. The runs used model-specific boot ROMs, captured every page after press and release, checked wraparound and returned to WX00. The extra Down view was captured separately.

| Emulator | Profiles run | WX00 | WX0E, black pixels on LY 9 | EDGE 0E |
| --- | --- | --- | ---: | --- |
| vibeEmu 59fb5f6 | CGB 0/A/B/C/D/E, AGB0, AGB | Right, black line | 0 | Short ruler only |
| SameBoy 1.0.2 (5b88346) | CGB 0/A/B/C/D/E, AGB-A, GBP-A | Left, one black pixel | 8 | Long bar and short ruler |

All 16 runs produced the same serial transcript. Cases 02 and 09 read `3000`, all others read `3330`. Both emulators put the block on the right for 02 and 09, and on the left for every other case except the disputed 00. On 0E the isolated difference is confined to x=0–7 on LY 9. The other 15 ordinary pages matched pixel for pixel. The matching STAT samples on WX00 are why the visual measurement matters.

After the WX change in vibeEmu `e13b3f2`, we repeated the 17 cases and EDGE 0E on all eight vibeEmu models. Only WX00 changed. It now shows the left block and one black pixel on line 9. The complete serial transcript stayed the same. In a separate negative control we changed one byte of the verifier’s expected modes. SameBoy CGB C sent `FAIL TIME WX` and displayed the [failure screen](../tests/ppu/window_wx_trigger_timing/reference/verify-fail.png).

## Cartridge readback

Two writes of the [initial build](https://github.com/vulcandth/vibe-gb-tests/commit/c290227b02b400d7420b790b7aa1e749f7989b29) through a Joey Jr returned zeros at `2000–203F`, changing 20 bytes of the font despite a valid header. The cause is unknown. The current layout places the font at `2100` and leaves the affected range unused. The timed routines are byte-identical. All 16 profiles produced the same frames and serial data as before the move. Check the entire cartridge against the image hash before collecting results.

## Comparison with the Game Boy Player recording

The recording shows the sprite in all three Gold scenes. An earlier comparison picked the next video frame in each case, where the disputed positions show background. To align each scene independently, we excluded the upper 16 LCD rows and used only positions whose colors changed between the target sample and an immediate neighbor. We tried eleven video frames, then ran the reverse comparison against eleven game samples. Both searches selected the pairs below. The recording later shows game sample 602,536 across two video frames (722,603 and 722,604), so a single fixed offset does not describe the entire sequence. [Console recording around the three scenes](https://www.youtube.com/watch?v=Nj45jxkjSYs&t=12041s)

| Movie sample | Video frame (zero-based, 60 fps) | Independent alignment pixels | Disputed pixels closer to vibeEmu |
| ---: | ---: | ---: | ---: |
| 602,512 | 722,579 | 741 | 8 of 8 |
| 602,533 | 722,600 | 236 | 4 of 4 |
| 602,534 | 722,601 | 244 | 3 of 3 |

![The Game Boy Player shows the green, orange and dark sprite pixels that vibeEmu draws in the three samples.](gold-slot-alignment.png)

The plotted recording colors use the median from the central 4×4 video pixels of each 6×6 game pixel in the 1080p recording. The emulator colors use uncorrected RGB555. Compression and color conversion affect exact RGB values. The retail measurements independently support the same sprite-selection behavior.

## Original HBlank runs

The v1 image had SHA-256 `923b2c3a86fd22204f1466264bb4f90e2afa8c1089586cb8ef0fa716d25d89d2`. Compare the predictions below with the [console readings](../tests/ppu/oam_dma_sprite_fetch_hblank/).

| Emulator | Modes tested | SCAN | NEXT | TOP |
| --- | --- | --- | --- | --- |
| vibeEmu, `02f83fb` | CGB 0/A/B/C/D/E, AGB0, AGB | 07C8 | A9B6 | 07C8 |
| SameBoy 1.0.2 | CGB 0/A/B/C/D/E, AGB-A | 5F7D | AAC4 | FDBA |
| Gambatte, BizHawk 2.9.1 core | CGB, GBA compatibility | 9B3A | 3F1D | 9B3A |
| Emulicious, March 2026 build | CGB | 5EBC | BDCF | 5EBC |

All tested models produced 8 for the empty control and 26 for the loaded control. On CGB-C, vibeEmu and SameBoy differed at 10 of 24 launches for SCAN, five for NEXT, and 13 for TOP. Each emulator produced the same readings across its tested CGB and AGB models where both were available. Testing both physical consoles matters because the models can share an assumption. An unexpected hardware code is a valid observation if the controls succeeded. [Raw measurements](../tests/ppu/oam_dma_sprite_fetch_hblank/reference/profiles.tsv)

The comparison checked all 23,040 pixels against a separate renderer that recomputed the codes from measured RAM.

The SameBoy checks included repeat cold boots with different random seeds, raw pages 00, 01 and 17, wraparound in both directions, and returning to the summary with B. The survey took 394 frames (about 6.6 seconds) after scene setup on the AGB-A model. Two separately assembled negative controls exercised the failure display. Moving `READ_AT` from 151 to 168 produced `CHECK / FLAG 01 / EMPTY 00 / FULL 09`. Hiding every sprite in the loaded control produced `CHECK / FLAG 02 / EMPTY 08 / FULL 08`. The calibration-negative images are development fixtures.

## Reproduce the current cartridges

From the repository root, set `SAMEBOY_SRC` to the SameBoy 1.0.2 source root, `SAMEBOY_LIB` to its native library archive and `CGB_BOOT` to a matching retail boot ROM. The driver writes RAM from C200, a 160×144 framebuffer with red intensity 0–31, and the actual outgoing link bytes. The checker recalculates all three CRCs from the raw points, independently renders the whole page, and compares the complete link transcript.

```sh
make verify-release
testdir=tests/ppu/oam_dma_sprite_fetch_hblank
cc -O2 -I"$SAMEBOY_SRC" tools/run_sameboy.c "$SAMEBOY_LIB" -lz -lm -o build/run-test
build/run-test 515 build/oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc "$CGB_BOOT" build/measure R
python3 "$testdir/check_screen.py" build/measure --measure --model CGB --page 1 --serial
build/run-test 515 build/oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc "$CGB_BOOT" build/verify R
python3 "$testdir/check_screen.py" build/verify --model CGB --page 0 --serial
```

515 selects CGB C. For AGB use 519, the AGB firmware and `--model GBA`. Pressing Right selects point 00 in the measurement build. The verification build stays on the result. The measurement emits a summary and 24 points even on a previously unseen CRC. The verification example on SameBoy 1.0.2 emits `FAIL CGB 5F7D AAC4 FDBA 00`. During development a calibration-negative variant hid all sprites in the loaded control. This produced `FAIL CGB 5F7D AAC4 FDBA 02` and the calibration diagnostic screen.

Both v3 builds reproduce all 72 raw values from their preceding images on vibeEmu and SameBoy in CGB C and GBA modes. The four pass/mismatch summary screenshots are identical to the corresponding v2 screens. The [historical release](https://github.com/vulcandth/vibe-gb-tests/tree/03c76a51dd7905b93dce416d223f69c9b21cb012/roms/oam-dma-survey/validation.md) includes the original v1 driver commands and pinned emulator details.

## Revision sweep after the retail timing fix

The original v1 measurement image and both v3 images were cold-booted in each mode below. All three cartridges produced identical 72-byte curves within each emulator/model pair. The v3 verifier reads the hardware family at boot. Its title reports whether the collected readings match that family's retail profile. A passing emulator run on CGB 0, A or E remains a prediction for that physical revision.

| Core | Models run individually | SCAN | NEXT | TOP | v3 verifier |
| --- | --- | --- | --- | --- | --- |
| vibeEmu 0c4c208 | CGB 0, A, B, C, D, E | 07C8 | 3C53 | 5659 | PASS CGB |
| vibeEmu 0c4c208 | AGB0, AGB | 07C8 | AAC4 | 5659 | PASS GBA |
| SameBoy 1.0.2 | CGB 0, A, B, C, D, E | 5F7D | AAC4 | FDBA | FAIL CGB |
| SameBoy 1.0.2 | AGB-A, Game Boy Player A | 5F7D | AAC4 | FDBA | FAIL GBA |

All runs passed the timing controls. The checks independently recomputed the CRCs, compared the entire summary framebuffer, and checked the outgoing serial bytes on both v3 cartridges. All six vibeEmu CGB runs also matched every photographed CGB C point. The Game Boy Player configuration in SameBoy uses its AGB-A silicon model.
