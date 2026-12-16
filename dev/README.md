# Emulator runs and development notes

[Choose a test](../README.md) · [Capture with SameBoy](#capture-with-sameboy) · [HBlank](#hblank) · [Frame start](#frame-start-and-sprite-fetch) · [Sprite selection](#sprite-selection) · [Window trigger](#window-trigger) · [Top-edge sprites](#top-edge-sprites) · [Sprite tile fetch](#sprite-tile-fetch)

The [LANE, SCAN and HOLD guide](dma_triplet/) describes the three-test cart, the TAS recordings behind it and the [console photos and collection build](dma_triplet/#console-results).

## Emulator results

These are verifier runs. The test guides give the console readings used to judge them. The same value applies to both CGB and GBA unless the table lists a difference.

| Reading | vibeEmu | SameBoy 1.0.2 | Gambatte `631fcd1` |
| --- | --- | --- | --- |
| HBlank, SCAN / NEXT / TOP | CGB `07C8 3C53 5659`, GBA `07C8 AAC4 5659` | `5F7D AAC4 FDBA` | `9B3A 3F1D 9B3A` |
| Frame start, ROW0 / ROW1 | `4A4A 4A4A` | `3037 3037` | `4A4A 4A4A` |
| WORD DMA | Ten columns on CGB, eight on GBA | Eight on both | No dashes |
| SLOT, each scene | `Y 4F49` | `N 0F66` | `Y 4F49` |
| WX, all sent `PASS TIME WX` | Four matching pictures | Extra 8 × 64 bar on EDGE 0E | Four matching pictures |
| TOP 01, row 286 | `08`, left dash | `06`, no dash | `08`, left dash |
| BUS 01, all sent `PASS TIME BUS` | A 118 starts long. Page B has an extra sprite on CGB. | A 118 starts long. GBA pattern on page B. | No right sprite below CTRL on A. Neither sprite below CTRL on B. |

- [vibeEmu e13b3f2](https://github.com/vulcandth/vibeEmu/commit/e13b3f2531a078df3853a4c0b8f203e743f250b1) includes the [WX fix](https://github.com/vulcandth/vibeEmu/pull/476). We used this build for the first four tests and [14216ea](https://github.com/vulcandth/vibeEmu/commit/14216eafbca1cdc1dc8f59a5309224b4a2993861) for TOP 01 and the original BUS 01 measurements. We reran the BUS verifier on [4959caa](https://github.com/vulcandth/vibeEmu/commit/4959caa19868c57faac3321a68eda5c066fe95e0). Models were CGB 0/A/B/C/D/E, AGB0 and AGB.
- [SameBoy 1.0.2](https://github.com/LIJI32/SameBoy/tree/5b883465370bc7ad5a3576d26e7cee2ec553d3a0) ran CGB 0/A/B/C/D/E, AGB-A and Game Boy Player A. The last two share the AGB-A model.
- Gambatte `631fcd10d32d95a78dc4418fac168997ad33561a` was the core used for the BizHawk 2.5.2 Pokémon Yellow replay. We used CGB and AGB boot settings and read the outgoing byte at the start of each transfer. That checks the ROM’s output but says nothing about link timing.

## Capture with SameBoy

Run the examples from the repository root. Set `SAMEBOY_SRC` to the SameBoy 1.0.2 source directory, `SAMEBOY_LIB` to the path of its built `libsameboy.a`, and `CGB_BOOT` and `AGB_BOOT` to the corresponding boot ROM files. The commands use a C compiler, zlib and the [suite build tools](../README.md#build-from-source).

```sh
make verify-release
cc -O2 -I"$SAMEBOY_SRC" tools/run_sameboy.c "$SAMEBOY_LIB" -lz -lm -o build/run-test
```

The [driver](../tools/run_sameboy.c) takes a model number, test ROM, boot ROM, output prefix and optional buttons. `515` selects CGB C and `519` selects AGB-A. Each letter in `RLUDAB` is a separate press. The driver waits 900 frames before input and saves three files after the last release.

| File | Contents |
| --- | --- |
| `.serial` | Bytes sent by the ROM |
| `.bin` | 128 bytes from `C200`, or from the hex address in `GB_REPORT_BASE` |
| `.pix` | 160 × 144 bytes in row order, with red intensity from 0 to 31 |

**A successful capture can contain a failing verdict.** For example, the HBlank checker below can confirm that the CRCs, serial line and pixels agree with the RAM dump even when the ROM reports `FAIL CGB`.

### HBlank timing

```sh
dir=tests/ppu/oam_dma_sprite_fetch_hblank
build/run-test 515 build/oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc "$CGB_BOOT" build/measure R
python3 "$dir/check_screen.py" build/measure --measure --model CGB --page 1 --serial
build/run-test 515 build/oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc "$CGB_BOOT" build/verify
python3 "$dir/check_screen.py" build/verify --model CGB --page 0 --serial
cat build/verify.serial
```

Page 1 shows point `00`. The verifier stays on page 0. Expect `FAIL CGB 5F7D AAC4 FDBA 00` on this SameBoy build.

### Frame-start control

```sh
rom=build/oam_dma_frame_start_and_obj_fetch_pixels_measure-v1-cgb-agb.gbc
GB_REPORT_BASE=c300 build/run-test 515 "$rom" "$CGB_BOOT" build/frame L
python3 tests/ppu/oam_dma_frame_start_and_obj_fetch_pixels/check_capture.py build/frame CGB 4
```

Left wraps to `WORD CTRL`. The checker verifies the serial readings against RAM and checks all twelve rows of the ten-sprite control. To inspect `WORD DMA` instead, use `RRR` and page 3. Check the pattern yourself on that page.

### Single-sprite summary

```sh
rom=build/oam_dma_release_sprite_selection_measure-v1-cgb-agb.gbc
build/run-test 519 "$rom" "$AGB_BOOT" build/slot
python3 tests/ppu/oam_dma_release_sprite_selection/check_capture.py build/slot.serial --ram build/slot.bin
```

### Window and edge

```sh
rom=build/window_wx_trigger_timing_measure-v1-cgb-agb.gbc
check=tests/ppu/window_wx_trigger_timing/check_capture.py
build/run-test 515 "$rom" "$CGB_BOOT" build/wx
python3 "$check" build/wx.serial --ram build/wx.bin --pixels build/wx.pix
build/run-test 515 "$rom" "$CGB_BOOT" build/edge D
python3 "$check" build/edge.serial --ram build/edge.bin --pixels build/edge.pix --edge
```

The long bar covers 512 pixels when present. The short ruler covers 120. SameBoy 1.0.2 shows both. The [console result](../tests/ppu/window_wx_trigger_timing/#console-results) shows only the ruler.

## HBlank

The [console readings](../tests/ppu/oam_dma_sprite_fetch_hblank/#console-results) came from `oam-dma-survey-v1.gbc`, SHA-256 `923b2c3a86fd22204f1466264bb4f90e2afa8c1089586cb8ef0fa716d25d89d2`. [Original build and validation notes](https://github.com/vulcandth/vibe-gb-tests/tree/03c76a51dd7905b93dce416d223f69c9b21cb012/roms/oam-dma-survey/validation.md) · [Raw emulator readings](../tests/ppu/oam_dma_sprite_fetch_hblank/reference/profiles.tsv)

| Original build | Models | SCAN | NEXT | TOP |
| --- | --- | --- | --- | --- |
| vibeEmu `02f83fb` | CGB 0/A/B/C/D/E, AGB0, AGB | 07C8 | A9B6 | 07C8 |
| SameBoy 1.0.2 | CGB 0/A/B/C/D/E, AGB-A | 5F7D | AAC4 | FDBA |
| Gambatte, BizHawk 2.9.1 core | CGB, GBA | 9B3A | 3F1D | 9B3A |
| Emulicious, March 2026 build | CGB | 5EBC | BDCF | 5EBC |

All four produced empty and loaded control values of 8 and 26 decimal. On CGB C, vibeEmu and SameBoy differed at 10 of 24 SCAN launches, five NEXT launches and 13 TOP launches. None predicted the difference between CGB and GBA on NEXT.

We repeated v1 and both v3 ROMs on all eight models in each of [vibeEmu 0c4c208](https://github.com/vulcandth/vibeEmu/commit/0c4c208e1f31d32a8ef0045d6805f34e60f9fa36) and SameBoy 1.0.2. All 72 readings agreed across ROMs within each model. The v3 results matched the verifier table at the top of this page. All six vibeEmu CGB models also matched every photographed CGB C point.

[Frame boundary investigation](https://github.com/vulcandth/vibeEmu/issues/471) · [Following scanline investigation](https://github.com/vulcandth/vibeEmu/issues/472)

The v3 checks covered serial output and all 23,040 summary pixels. In CGB C and GBA mode the v3 summaries matched v2. SameBoy checks also covered repeated boots with different seeds, pages `00`, `01`, `17`, wraparound and **B**. Measurement took 394 frames after setup on AGB-A.

Two deliberate changes tested fault reporting. Moving `READ_AT` from 151 to 168 gave flag `01` and controls `00 09`. Hiding the loaded sprites gave flag `02` and controls `08 08`. The v3 verifier reported `FAIL CGB 5F7D AAC4 FDBA 02` for the second case.

## Frame start and sprite fetch

[Measurement ROM](../tests/ppu/oam_dma_frame_start_and_obj_fetch_pixels/) v1 SHA-256 `13925bac3b455421fb451d7532cb95d4e6c2adbfa443c9485f37cbebec67e8e7`.

The original runs used vibeEmu `0c4c208` and SameBoy 1.0.2 on the same eight models per emulator as the verifier comparison. Every run gave `08` for the empty control, `1C` for the loaded control and ten columns on `WORD CTRL`. The row checksums and `WORD DMA` patterns were the same as in the table above.

Both row measurements differed at phases `06–0A`. At `08`, vibeEmu read `11` and drew five bars on row 0. SameBoy read `10` and drew four. The [console observations](../tests/ppu/oam_dma_frame_start_and_obj_fetch_pixels/#console-results) cover the summary and WORD DMA pattern, so the individual phase values are still predictions.

## Sprite selection

[Measurement ROM](../tests/ppu/oam_dma_release_sprite_selection/) v1 SHA-256 `5617353c92e2fa30d751b8c51be37d0e5a9bfe81c4e8f46448db569a4af3e380`.

We reproduced the original measurement transcripts on all eight models in vibeEmu `e13b3f2` and all eight in SameBoy 1.0.2. Every run chose sample `0C` in each scene.

For the visible sprite, both emulators returned `03` before the target slot and `07` after it. At the target, vibeEmu returned `07` and SameBoy `03`. Changing the last two source bytes made no difference.

In separate AGB runs, the eight target pixels were black whenever the mode 3 bit was set and white whenever it was clear, across all 180 trials in each emulator. The summary and six detail pages agreed with the raw readings. Suppressing the test sprite in a separate build produced `CHECK` and three `X` results.

### Pokémon Gold recording

The [Game Boy Player recording](https://www.youtube.com/watch?v=Nj45jxkjSYs&t=12041s) shows the sprite in all three scenes. An earlier comparison picked the following video frame each time, showing background instead. A single offset fails because some game samples, including 602,536, appear twice in the recording.

We matched each sample independently. We excluded the top 16 LCD lines containing the disputed pixels, then compared only pixels that changed between the sample and either neighbor. Searching eleven video frames and then reversing the search over eleven game samples selected the same pairs.

| Movie sample | Video frame (zero-based, 60 fps) | Pixels used for alignment | Disputed pixels closer to vibeEmu |
| ---: | ---: | ---: | ---: |
| 602,512 | 722,579 | 741 | 8 of 8 |
| 602,533 | 722,600 | 236 | 4 of 4 |
| 602,534 | 722,601 | 244 | 3 of 3 |

![Game Boy Player and emulator colors at the disputed sprite pixels](gold-slot-alignment.png)

The plot uses the median of the central 4×4 video pixels in each 6×6 game pixel of the 1080p recording. Emulator colors use uncorrected RGB555. Compression and color conversion limit exact color comparisons.

## Window trigger

[Measurement ROM](../tests/ppu/window_wx_trigger_timing/) v1 SHA-256 `01d7a51ea40d80f66ac3d0f1874742619a2e079338d235252955d86c77834360`.

During Horn Drill in Pokémon Yellow (TAS 6985S, sample 197737), the instruction at PC `7DA4` changes WX from 8 to 7 on line 9. The standalone ROM recreates the write with its own graphics. vibeEmu and SameBoy agreed on the STAT readings but each missed a different visual result.

| Measurement page | vibeEmu `59fb5f6` | SameBoy 1.0.2 |
| --- | --- | --- |
| WX00 | ![Right block, black line](../tests/ppu/window_wx_trigger_timing/reference/vibe-wx00.png) | ![Left block, one dark pixel on line 9](../tests/ppu/window_wx_trigger_timing/reference/same-wx00.png) |
| EDGE 0E | ![Short ruler only](../tests/ppu/window_wx_trigger_timing/reference/vibe-edge.png) | ![Long bar above the ruler](../tests/ppu/window_wx_trigger_timing/reference/same-edge.png) |

The v1 measurement ran from an MBC3000. The four photos per console show WX00, EDGE 0E, WX01 and WX02 in that order. Photo IDs were 1000009661–1000009664 (GBA), 1000009665–1000009668 (CGB B), 1000009670–1000009673 (CGB C) and 1000009674–1000009677 (blue CGB identified as D in the earlier runs).

All eight profiles per emulator gave `3000` on cases `02` and `09` and `3330` elsewhere. Those two cases showed a right block in both emulators. Of the 17 ordinary pages, only WX00 and WX0E differed. On WX0E, SameBoy drew eight black pixels at x=0–7 on line 9 and vibeEmu drew none. We also checked wraparound and returning to WX00.

With vibeEmu `e13b3f2`, only WX00 changed across the 17 cases and EDGE view. It now shows the left block and one black pixel on line 9.

Changing one expected mode in a separate verifier build produced `FAIL TIME WX` and the [failure screen](../tests/ppu/window_wx_trigger_timing/reference/verify-fail.png) on SameBoy CGB C.

### Cartridge readback

After two writes of the [initial build](https://github.com/vulcandth/vibe-gb-tests/commit/c290227b02b400d7420b790b7aa1e749f7989b29) through a Joey Jr, bytes `2000–203F` read back as zeros. This changed 20 font bytes despite a valid header. The cause is unknown.

Moving the font to `2100` left the timing code unchanged. All 16 profiles produced the same frames and serial bytes after the move. To check a cartridge, compare the full 32 KiB image against the measurement hash above.

## Top-edge sprites

[TOP 01](../tests/ppu/oam_dma_top_edge_sprite_pixels/) follows a disagreement during the Hive Badge sequence of [Pokémon Silver, TASVideos 6793S](https://tasvideos.org/6793S). The [Game Boy Player recording](https://www.youtube.com/watch?v=Ou-vCcvj1zY) is too soft to settle five pixels on the second scanline.

At input samples 89,930, 90,026, 90,098, 90,510, 90,534, 90,558 and 90,582, vibeEmu and Gambatte show five dark pixels at X 83–87, Y 1. SameBoy shows the background. The sample numbers count input intervals from 1. Pixel coordinates and sprite slots start at 0.

In all seven samples of the AGB replay, vibeEmu finished the normal-speed store at PC `FF82` on line 153, dot 286. SameBoy logged the same write of `C3` to `FF46` four dots earlier at the write callback, before the instruction finished. Transfer activity extends into sprite selection on line 1. SameBoy entered drawing with no sprites selected on that line. At 89,930 and 90,510, the Gambatte and SameBoy snapshots agree on all 160 OAM bytes. Those snapshots alone cannot tell us which sprites the PPU selected.

The test retains slots 8 and 9 (`0C 60 20 23` and `0C 58 21 23`), hides the other sprites and uses original stripe tiles. The left stripe covers X 83–87 and the right covers X 89–94. The control rows isolate their timing cost. The [earlier slot test](../tests/ppu/oam_dma_release_sprite_selection/) measures timing with one sprite. TOP 01 checks the picture as well.

Measurement v1 SHA-256 is `315cb12fe74fc138bfb5527f7c78aafbcdd6f955d1bf5fc8c4a120cc8bfa30cc`.

The MBC3000 readback matched the measurement ROM byte for byte. The [console readings](../tests/ppu/oam_dma_top_edge_sprite_pixels/#console-results) come from photos of the measurement screen, without a serial capture. Photo IDs were `1000009678.jpg` (GBA), `image-1797058389233.jpg` (CGB B), `image-1797058428932.jpg` (CGB C) and `image-1797058487212.jpg` (CGB D). All four show `08` and the left sprite alone at 286. This supports vibeEmu’s interpretation of the Silver scene. The test isolates two sprites and cannot establish the rest of the game frame.

| Emulator | Models | Measurement serial output |
| --- | --- | --- |
| [vibeEmu 14216ea](https://github.com/vulcandth/vibeEmu/commit/14216eafbca1cdc1dc8f59a5309224b4a2993861) | CGB 0/A/B/C/D/E, AGB0, AGB | `TOP 01 00 06 08 0B 0B 08 06` |
| [SameBoy 1.0.2](https://github.com/LIJI32/SameBoy/tree/5b883465370bc7ad5a3576d26e7cee2ec553d3a0) | CGB 0/A/B/C/D/E, AGB-A, Game Boy Player A | `TOP 01 00 06 08 0B 0B 06 06` |
| [Gambatte 631fcd1](https://github.com/pokemon-speedrunning/gambatte-speedrun/tree/631fcd10d32d95a78dc4418fac168997ad33561a) | CGB, AGB | `TOP 01 00 06 08 0B 0B 08 06` |

We used the CGB0 boot ROM on CGB 0, the CGB boot ROM on A–E and Gambatte CGB, the AGB0 boot ROM on AGB0 and the AGB boot ROM on the other Advance profiles. For TOP 01 we rebuilt Gambatte on Linux. We added `src/interrupter.cpp` and `src/mem/huc3.cpp` to the BizHawk Makefile, included `../common` and parenthesized the type in `sizeof(gambatte::uint_least32_t)` in `GB::blitTo`.

| [vibeEmu measurement](../tests/ppu/oam_dma_top_edge_sprite_pixels/reference/vibe.png) | [SameBoy measurement](../tests/ppu/oam_dma_top_edge_sprite_pixels/reference/sameboy.png) |
| --- | --- |
| Left dash at the top and on 286 | No dash at the top or on 286 |

Verifier v1 SHA-256 is `e19b883d9a982404f4ae876c55e90c3e89ef22be64d335fac50dcd08d2d65b3a`. All eight vibeEmu profiles and both Gambatte modes sent `PASS TIME TOP` and matched the pass picture. All eight SameBoy profiles sent `FAIL TIME TOP` and matched the example failure picture. Each comparison covered all 23,040 pixels.

In separate vibeEmu CGB C runs, changing any one of the seven expected bytes (fault flag and six counts) produced `FAIL TIME TOP`. Making the left stripe transparent kept `PASS TIME TOP` but changed 45 pixels. This is why the verifier requires a picture check.

## Sprite tile fetch

[BUS 01](../tests/ppu/oam_dma_obj_tile_fetch/) measurement v1 SHA-256 `c340249de702b547387a07875668c06f6b508006460a95ade323cd561f17b3c9`.

In [Pokémon Crystal, TASVideos 6395S](https://tasvideos.org/6395S), 40 of the 60 non-startup samples where Gambatte alone differs touch lines 128–130. Two examples on line 129 appear to give opposite answers in the [Game Boy Player recording](https://www.youtube.com/watch?v=Q7z9mKgr00w).

| Page | Input sample | Sprite X positions on screen | Disputed pixels | Recording |
| --- | ---: | --- | --- | --- |
| A | 31,355 | 16 and 24 | 7 at X 24–31 | Two dark/light pixels favor Gambatte, but eight outside the disputed area also differ. Alignment is uncertain. |
| B | 44,378 | 64 and 72 | 10 at X 67–76 | All ten favor vibeEmu and SameBoy. No other dark/light pixels differ. |

We replayed the inputs from power-on through sample 44,384 on AGB with RTC divisor offset −90. The cartridge SHA-1 was `f4cd194bdee0d04ca4eac29e09b8e4e9d818c133`. We used the same core versions and boot images as [TOP 01](#top-edge-sprites). The vibeEmu driver linked the release core built for PR #477, whose emulation code matches `14216ea`. Both disagreements reproduced. Each line below gives the frame CRC-32 over 160 × 144 little-endian RGB555 values stored as 32-bit words, red in the low bits.

| Sample | vibeEmu and SameBoy | Gambatte |
| --- | --- | --- |
| 31,355 | `1982529B` | `8670084C` |
| 44,378 | `A214BDCA` | `334A5FD0` |

In both samples the game writes `C4` to `FF46` at PC `FF82`. In vibeEmu the store completes 46 dots into mode 3 on line 129, at dot 126. The PPU has already selected slots 8 and 9. The window is on, LCDC is `E3`, WX is 7 and WY, SCX and SCY are zero. For both samples all 160 pre-transfer OAM bytes in vibeEmu and SameBoy match Gambatte’s post-transfer dump. A final OAM dump cannot tell us what the PPU read during the copy.

The GAME trial keeps the first ten OAM entries, normal speed, register settings, transfer source and launch timing. All later entries are hidden. Slots 8 and 9 swap left/right order between layouts. The numbered trials move the launch by up to two machine cycles either way. We checked the `FF82` completion times in vibeEmu. The labels are emulator coordinates, with no claim to a physical dot measurement.

### Reproduce the comparison

After [building the driver](#capture-with-sameboy), capture both pages on AGB-A.

```sh
rom=build/oam_dma_obj_tile_fetch_measure-v1-cgb-agb.gbc
check=tests/ppu/oam_dma_obj_tile_fetch/check_capture.py
build/run-test 519 "$rom" "$AGB_BOOT" build/bus-a
build/run-test 519 "$rom" "$AGB_BOOT" build/bus-b R
python3 "$check" build/bus-a
python3 "$check" build/bus-b
```

The decoder checks the serial line against RAM and reports the two sprites from left to right on each trial. It prints any unfamiliar eight-pixel pattern as hex. Keep the full picture to catch changes outside these positions.

The measurement ROM gave `BUS 01 00 05 05 05 05` on all [18 settings](#emulator-results). All passed the timing verifier. None matched the [console pictures](../tests/ppu/oam_dma_obj_tile_fetch/#console-results) on both pages across both models. Each pair below links to the original measurement capture. Both repeats agreed and GAME matched 126.

| Settings | Page A | Page B |
| --- | --- | --- |
| vibeEmu CGB | [118 starts long](../tests/ppu/oam_dma_obj_tile_fetch/reference/cgb-a.png) | [GAME split, short](../tests/ppu/oam_dma_obj_tile_fetch/reference/cgb-b.png) |
| vibeEmu Advance and all SameBoy settings | [118 starts long](../tests/ppu/oam_dma_obj_tile_fetch/reference/agb-a.png) | [GAME short, short](../tests/ppu/oam_dma_obj_tile_fetch/reference/agb-b.png) |
| Gambatte | [GAME long, blank](../tests/ppu/oam_dma_obj_tile_fetch/reference/gambatte-a.png) | [GAME both blank](../tests/ppu/oam_dma_obj_tile_fetch/reference/gambatte-b.png) |

The GBA GAME pairs agree with vibeEmu and SameBoy on both layouts. This gives a controlled result for the two disputed sprite fetches. It does not resolve alignment of the full video frames. Only A 118 differs on the Advance profiles. On CGB, vibeEmu also draws an extra left marker on every transfer row of B.

In temporary AGB builds on vibeEmu, redirecting the timed DMA writes to HRAM made every pair match CTRL. Replacing the first eight slots’ tile numbers with a blank tile removed the short dashes on GAME while preserving the control. Neither change altered the serial readings. Sampling LY instead of STAT produced `BUS 01 01 00 00 00 00` and the ERR header.

For the verifier, the same LY substitution produced `FAIL TIME BUS`. Redirecting the launch to HRAM produced `PASS TIME BUS` with two long dashes everywhere. It fails the picture check.

## MAP 01

[MAP 01](../tests/ppu/oam_dma_obj_tile_fetch/#map-01) measurement v1 SHA-256 `9cc07f49138109d824b863351114d7a4f00e8fb04f0a5c88dda8f84c1f4bc534`. Use the BUS capture commands above with `oam_dma_obj_tile_source_measure-v1-cgb-agb.gbc`. The decoder picks the sprite positions from the serial prefix and page byte.

The CGB BUS B fetches occur at mode 3 dots 89 and 108 in vibeEmu. On the 126 trial that means 10 and 15 DMA writes have completed. The left sprite disappears on the consoles at all five launch times. A different whole OAM word can explain a change of shape, but BUS leaves many rows transparent. MAP fills those rows. A priority window hides setup lines and leaves color zero behind both sprites on each sample line.

We ran MAP on the same 18 settings as BUS. The vibeEmu build, now committed as `158f6a1`, selects OAM word zero one dot before the first DMA write in native normal speed. This change affects BUS A 118. MAP starts its sprite fetches later. All settings gave `MAP 01 00 05 05 05 05`. CTRL was two long dashes. L means long, S short, D split and E two pixels at each end of one sprite.

| Model | MAP A in order 118, 122, 126, 130, 134, GAME | MAP B below CTRL |
| --- | --- | --- |
| CGB B/C/D photos | DD DS DS DD DD DS | DD |
| GBA photos | DD SD SS DS DD SS | DD |
| vibeEmu CGB | SD SS DS DD SD DS | DD |
| vibeEmu Advance and SameBoy | DD SD SS DS DD SS | DD |
| Gambatte | EE EE EE EE EE EE | EE |

## TAG 01

[Measurement v1](../tests/ppu/oam_dma_obj_tile_fetch/#tag-01) SHA-256 `6430f1639978fe8bcde5a8e6959259bdc13925e4ecfe0d13b2467292fc6f807c`. We tested both pages and the return to A on the eight profiles each in SameBoy 1.0.2 and a local build of [vibeEmu PR 478](https://github.com/vulcandth/vibeEmu/pull/478). All sent `TAG 01 00 05 05 07 07`.

### Console photos

| Console | TAG A | TAG B |
| --- | --- | --- |
| CGB B | 1000009722 | 1000009723 |
| CGB C | 1797386618062 | 1797386624211 |
| CGB D | 1797386683629 | 1797386690457 |
| GBA | 1000009720 | 1000009721 |

The cartridge readback matched the measurement hash above. The title counts match across all four consoles. The [pictures](../tests/ppu/oam_dma_obj_tile_fetch/#tag-01) differ. In particular, both CGB repeats at B 122 show four small strokes, while the GBA shows two short solid marks. The photos do not establish serial output or flicker.

### Emulator comparison

All [18 settings](#emulator-results) gave `TAG 01 00 05 05 07 07` on the measurement and `PASS TIME TAG` on the verifier. The table describes the two sprites beside each label below CTRL. The separate sprite at the far left of B is excluded.

| Emulator | A | B |
| --- | --- | --- |
| [vibeEmu 0fb3820](https://github.com/vulcandth/vibeEmu/commit/0fb3820010c062ca9f52701b58b18b92b491bdc0), CGB | Matches CGB | Left splits at 118. Both stay solid at 122. |
| vibeEmu 0fb3820, Advance | Matches GBA | Matches GBA |
| SameBoy 1.0.2, all profiles | Two short solid marks | Two short solid marks |
| Gambatte 631fcd1, both profiles | One 16-pixel bar | One 16-pixel bar |

The verifier run skipped boot in vibeEmu. SameBoy used the CGB 0, CGB or Advance boot ROM as appropriate. For Gambatte we rebuilt [the BizHawk core](https://github.com/pokemon-speedrunning/gambatte-speedrun/tree/631fcd10d32d95a78dc4418fac168997ad33561a) with the common headers, the omitted HuC3 and interrupt sources, and parentheses around the type in the display copy's `sizeof` expression.

On B the lead sprite uses raw X positions 11, 10, 9, 8 and 12 at 118 through 134. GAME repeats 126. In vibeEmu the pair at 122 fetches at mode 3 dots 98 and 117. The first fetch lands on a DMA write and the second one dot before another write. Retaining the previous OAM read on both dots explains why both sprites show the lead sprite's pattern. The photos establish the visible result. The internal mechanism remains an interpretation.
