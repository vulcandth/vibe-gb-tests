# vibe-gb-tests

Eleven sprite and window tests for Game Boy Color. We measured each case on CGB B, C and D and on a Game Boy Advance in CGB mode.

| Test | What it measures | Expected result |
| --- | --- | --- |
| [OAM DMA and HBlank](tests/ppu/oam_dma_sprite_fetch_hblank/) | How does copying sprite data to OAM affect when drawing ends and HBlank begins? | `PASS CGB` or `PASS GBA`. Only the `NEXT` checksum differs between the two. |
| [OAM DMA at frame start and during sprite fetch](tests/ppu/oam_dma_frame_start_and_obj_fetch_pixels/) | How long do the first two lines take to draw? Which sprites appear during a mid-line transfer? | `TIME PASS` **and** ten columns of dashes on CGB. On GBA, columns 6 and 10 are missing. |
| [Sprite selection as OAM DMA ends](tests/ppu/oam_dma_release_sprite_selection/) | Can a single sprite delay HBlank as the transfer finishes? | `PASS SLOT`. All three scenes show `Y 4F49`. |
| [Window trigger timing](tests/ppu/window_wx_trigger_timing/) | Does the window start if the CPU changes WX by one pixel at the left edge? | `TIME PASS`, left blocks on WX00 and WX01, a right block on WX02 and only a short bar on EDGE 0E. |
| [Top-edge sprites as OAM DMA ends](tests/ppu/oam_dma_top_edge_sprite_pixels/) | Which of two sprites can appear on the second scanline when DMA ends during sprite selection? | `TIME PASS`, a tiny dash at the top and a left dash alone on row 286. Row 282 shows both, row 290 neither. |
| [Sprite tile fetch during OAM DMA](tests/ppu/oam_dma_obj_tile_fetch/) | Which graphics appear when DMA starts after sprite selection? | `TIME PASS` and both pictures. On page B, GAME shows one short dash on CGB and two on GBA. |
| [MAP 01 follow-up](tests/ppu/oam_dma_obj_tile_fetch/#map-01) | Does the missing dash return when every tile row has ink? | `TIME PASS` and two pictures. Both marks return. On CGB the left mark splits on every row below CTRL. |
| [LANE 01](tests/ppu/oam_dma_obj_word_update/) | Which tile and attribute bytes does the PPU use when DMA updates a word during a sprite fetch? | `TIME PASS`. At 106 and 114 the right mark has a gap on CGB and is solid on GBA. |
| [SCAN 01](tests/ppu/oam_dma_scan_resume/) | Which adjacent sprites survive when DMA ends partway through an OAM scan? | `TIME PASS`. Only the right dash remains at 302. Both disappear at 306. |
| [HOLD 01](tests/ppu/oam_dma_vblank_obj_latch/) | Can a sprite fetched before VBlank affect the first line of the next frame? | `TIME PASS`. Look for a dash at the top left and `16` at 09, 0D and 10. |
| [TAG 01](tests/ppu/oam_dma_obj_tile_fetch/#tag-01) | Can a sprite reuse an earlier OAM read during DMA? | `TIME PASS` and both pictures. On page B at 122, both marks split on CGB and stay solid on GBA. |

## Choose a ROM

Get the [latest release](https://github.com/vulcandth/vibe-gb-tests/releases/latest). For **TOP**, **BUS**, **MAP**, **TAG** and [LANE, SCAN and HOLD](dev/dma_triplet/), use the `test-roms` artifact from the [build on main](https://github.com/vulcandth/vibe-gb-tests/actions/workflows/ci.yml?query=branch%3Amain). Version 1.0.0 includes the first four tests.

- **`vibe-gb-tests-verify.zip`** checks your results against the consoles. Each ROM sends a one-line serial verdict. **If the display says `TIME PASS`, check the picture too.** The CPU can measure timing but cannot read the finished picture.
- **`vibe-gb-tests-measure.zip`** gives the underlying readings and lets you explore individual cases. Use it to investigate a mismatch or test another hardware revision.

For automation, see `manifest.json` in the verification ZIP for serial lines (ASCII, ending in LF), timeouts, pictures and button presses. [tests.json](tests.json) is the source for both manifests.

## Emulator comparison

Results cover CGB and GBA unless noted. **Pass** includes any required pictures.

| Test | [vibeEmu](dev/#emulator-results) | SameBoy 1.0.2 | Gambatte `631fcd1` |
| --- | --- | --- | --- |
| OAM DMA and HBlank | Pass | Timing differs | Timing differs |
| Frame start and sprite fetch | Pass | Timing differs. Eight columns on both models. | Timing passes. No dashes. |
| Sprite selection | Pass | `N 0F66` in all three scenes | Pass |
| Window trigger | Pass | Extra long bar on `EDGE 0E` | Pass |
| Top-edge sprites | Pass | No top dash. Row 286 reads `06` and has no dashes. | Pass |
| Sprite tile fetch | Extra ink at A 118 and on CGB page B | Extra ink at A 118. Both models draw the GBA pattern on B. | Missing dashes on both pages |
| MAP | CGB left mark solid at 118, 122 and 134 on A. GBA passes. | GBA pattern on both models | Strokes at the outer edges below CTRL |
| LANE | Pass | Solid at 106 and 114 on CGB. GBA passes. | Missing right marks |
| SCAN | Pass | Neither sprite at 302 | Pass |
| HOLD | Pass | All counts `06`, no dash | All counts `06`, no dash |
| [TAG](dev/#tag-01) | CGB misses both splits at B 122. GBA passes. | GBA pattern on both models | One solid bar below CTRL on both pages |

We used vibeEmu `e13b3f2` for the first four tests, `14216ea` for TOP 01, `4959caa` for BUS 01 and [`158f6a1`](https://github.com/vulcandth/vibeEmu/commit/158f6a11c1c30624a6f485f22ca5cdc789637559) for MAP, LANE, SCAN and HOLD. We ran TAG on `0fb3820` from [PR #478](https://github.com/vulcandth/vibeEmu/pull/478). [BUS 01 results](tests/ppu/oam_dma_obj_tile_fetch/#console-results) show how all three emulators can pass the timing check while drawing different pictures. The [WX fix in PR #476](https://github.com/vulcandth/vibeEmu/pull/476) moved the WX00 block from right to left. The earlier build and SameBoy passed the timing check despite [different picture errors](dev/#window-trigger).

We ran CGB 0/A/B/C/D/E in both vibeEmu and SameBoy. We also ran AGB0 and AGB in vibeEmu, AGB-A and Game Boy Player A in SameBoy, and the BizHawk 2.5.2 Gambatte core in CGB and AGB modes. [Exact readings and builds](dev/#emulator-results)

The verifier suffix `cgbBCD-agb` names the measured hardware. Our GBA falls in the `AGB 0/A/A E` group reported by `which.gb`. Its exact chip revision is unknown. CGB 0, A and E have only been tested in emulators here.

## Build from source

With GNU Make, Python 3 and RGBDS 1.0.4, run `make -j` for ROMs in `build/`. `make check` checks headers and test data. `make verify-release` also builds and checks both ZIPs in `dist/`. [Run the ROMs separately](dev/#capture-with-sameboy) to test an emulator.

Each [test directory](tests/ppu/) contains a guide, `measure.asm` and `verify.asm`. MAP and TAG share the BUS directory. Their entry points are `source.asm` and `source_verify.asm` for MAP, and `tag.asm` and `tag_verify.asm` for TAG. [Contributing](CONTRIBUTING.md) · [Shared routines](lib/) · [Reproduction and development notes](dev/)

We developed these tests with AI assistance for [vibeEmu](https://github.com/vulcandth/vibeEmu) and recorded console results by hand. Explanations of the underlying hardware are interpretations. [MIT license](LICENSE)
