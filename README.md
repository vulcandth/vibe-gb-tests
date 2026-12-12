# vibe-gb-tests

Four Game Boy Color PPU tests, measured on CGB B, CGB C, CGB D and a Game Boy Advance running in CGB mode. Each test has one [source directory](tests/ppu/) and builds two ROMs.

| Test | What it checks | What to look for |
| --- | --- | --- |
| [OAM DMA and HBlank](tests/ppu/oam_dma_sprite_fetch_hblank/) | Does copying sprite data during sprite selection or drawing change when the LCD finishes a line? Includes the first line of the frame. | Three timing checksums. The middle one differs on GBA. |
| [OAM DMA at frame start and during sprite fetch](tests/ppu/oam_dma_frame_start_and_obj_fetch_pixels/) | Which sprites affect the first two lines after a transfer? Which columns survive a transfer during sprite fetch? | Timing verdict **and** ten columns of dashes on CGB or eight on GBA. |
| [Sprite selection at the end of OAM DMA](tests/ppu/oam_dma_release_sprite_selection/) | Can a single sprite still delay drawing as the transfer finishes? Tests three timings from Pokémon Gold. | All three rows read `Y 4F49`. |
| [Window trigger timing](tests/ppu/window_wx_trigger_timing/) | What happens when the CPU moves the window by one pixel just as drawing starts? Tests both directions. | Timing verdict, block position and a short bar at the left edge. |

[Download ROMs](https://github.com/vulcandth/vibe-gb-tests/releases/latest) · [Latest builds from main](https://github.com/vulcandth/vibe-gb-tests/actions/workflows/ci.yml) · [Machine-readable test list](tests.json)

**Use `verify` for regression tests.** Each ROM sends one ASCII line ending in LF. A timing pass covers only what the CPU can measure. For tests with a visual check, compare the LCD with the pictures in the guide. The verification archive includes the expected images and a manifest with the button sequence for each additional screen.

**Use `measure` to collect readings.** These ROMs run the same probes and report the raw results. Use them on other revisions or to investigate a mismatch. A timeout or a failed calibration gives no usable verdict.

## Emulator comparison

These are results for the listed builds. Each entry covers CGB and GBA unless marked otherwise. “Match” includes the required pictures. A mismatch describes just that test.

| Test | [vibeEmu 59fb5f6](https://github.com/vulcandth/vibeEmu/commit/59fb5f6) | SameBoy 1.0.2 | Gambatte (BizHawk 2.5.2 core)¹ |
| --- | --- | --- | --- |
| OAM DMA and HBlank | Match | Timing differs | Timing differs |
| Frame start and sprite fetch | Match | Timing differs, eight columns on both | Timing matches, no columns |
| End of OAM DMA | Match | No sprite delay at the three center timings | Match |
| Window trigger | Right block on WX00 | Extra long bar on EDGE 0E | Match |

The [vibeEmu WX change](https://github.com/vulcandth/vibeEmu/commit/e13b3f2531a078df3853a4c0b8f203e743f250b1) matches all four window screens. All three emulators report the same window timing verdict, so comparing serial output alone misses both differences.

¹ We ran the Gambatte core (`631fcd1`) used for the Yellow replay, with CGB and AGB boot settings. The vibeEmu and SameBoy runs covered CGB 0/A/B/C/D/E, plus AGB0 and AGB in vibeEmu and AGB-A and Game Boy Player A in SameBoy. [Run details and earlier builds](dev/)

The physical GBA falls in the AGB 0/A/A E group reported by which.gb. We have no separate measurements for those chips or for CGB 0/A/E. The test names use `cgbBCD-agb` for the measured profiles. The guides distinguish what was read on a console from emulator predictions.

## Build and contribute

Run `make -j` with RGBDS 1.0.4, GNU Make and Python 3. ROMs go in `build/`. Run `make check` to validate them or `make verify-release` to also build and check the two archives in `dist/`.

To edit a test, open its directory above. Start with `main.asm` for the shared code, `verify.asm` or `measure.asm` for the entry point, and `rom.mk` for the build rules. [Contributor guide](CONTRIBUTING.md) · [Shared routines](lib/)

Developed with AI assistance for [vibeEmu](https://github.com/vulcandth/vibeEmu). People ran the measurement ROMs on consoles and transcribed the results. The explanations of why the hardware behaves this way are interpretations. Corrections and new measurements are welcome. [MIT license](LICENSE)
