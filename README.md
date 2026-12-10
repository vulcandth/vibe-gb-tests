# vibe-gb-tests

RGBDS test cartridges for measuring Game Boy hardware and checking emulators against retail consoles. Each test has its own flashable ROM, hardware observations, expected outputs and reproduction instructions.

| Test | Run on | What it measures | Download |
| --- | --- | --- | --- |
| [OAM DMA sprite fetch and HBlank timing](roms/ppu/oam_dma_sprite_fetch_hblank/) | Game Boy Color and Game Boy Advance in CGB mode | Sprite-search and drawing timing when a transfer to sprite memory overlaps rendering | [Measure](dist/oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc) · [Verify](dist/oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc) |
| [OAM DMA at frame start and during sprite fetch](roms/ppu/oam_dma_frame_start_and_obj_fetch_pixels/) | Game Boy Color and Game Boy Advance in CGB mode | Timing on rows 0 and 1, and visible sprite pixels during a transfer | [Measure](dist/oam_dma_frame_start_and_obj_fetch_pixels_measure-v1-cgb-agb.gbc) · [Verify](dist/oam_dma_frame_start_and_obj_fetch_pixels_verify-v1-cgbBCD-agb.gbc) |
| [OAM DMA release and sprite selection](roms/ppu/oam_dma_release_sprite_selection/) | Game Boy Color and Game Boy Advance in CGB mode | Whether one sprite enters the first two lines when DMA ends during its OAM search slot | [Measure](dist/oam_dma_release_sprite_selection_measure-v1-cgb-agb.gbc) · [Verify](dist/oam_dma_release_sprite_selection_verify-v1-cgbBCD-agb.gbc) |

## Run and report a result

Choose a test from the table and follow its guide. Record the ROM version, console revision if known, and the reported values. Each guide explains the display, serial output, controls and evidence behind its expectations. The distributed images have [SHA-256 checksums](dist/SHA256SUMS).

## Cartridge names

Use a subsystem directory and a descriptive lowercase operation name, following [SameSuite](https://github.com/LIJI32/SameSuite). Names use `<behavior>_<measure|verify>-v<version>-<hardware>.gb[c]`. Keep both roles available as a test evolves. A measurement ROM can characterize an unknown revision. A verification ROM checks established expectations and stops on its result.

A measurement filename lists the hardware families where the probe can run. A verification filename lists the models or revisions for which a pass is expected. Omit the hardware suffix only for a universal test. For example, `cgbBCD` denotes CGB B, C and D. The `agb` label on this test refers to the tested GBA identification group. The test guide records the limits of that identification.

## Build the suite

Install RGBDS 1.0.4, GNU Make and Python 3. Run these commands at the repository root.

```sh
make -j
make verify-release
```

The default target builds all registered cartridges into `build/`, together with linker maps and debugger symbols. Individual images can also be built directly, for example `make build/oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc`. The release check runs each cartridge's checks, compares each build with its flash image and verifies the distribution checksums.

## Add a test

1. Create `roms/<subsystem>/<test>/` with an RGBDS entry point, a README and a `rom.mk`. GNU Make discovers that file automatically. Register the image names in `ROMS`, set the object target's `SOURCE`, declare any generated assets as prerequisites, and set the image target's `HEADER` flags. Add a validation target to `CHECKS`. The [PPU test build file](roms/ppu/oam_dma_sprite_fetch_hblank/rom.mk) shows how measurement and verification cartridges share their timing code.
2. Keep the experiment, hardware expectations and test-specific validators together. Shared assembly in [lib](lib/) provides link output, hexadecimal and text rendering, and CRC-16. Include just the routines used by the cartridge. RGBDS records source and asset dependencies during assembly.
3. Document the setup, measured hardware revisions and output format. Supply example screenshots and an externally observable verdict where the measurements support one. Keep unmeasured configurations distinguishable in the documentation.
4. Add the release image to `dist/`, append its SHA-256 to `dist/SHA256SUMS`, run `make verify-release`, and add the test to the table above. Keep earlier images identifiable so existing hardware reports remain reproducible.
