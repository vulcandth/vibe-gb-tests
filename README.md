# vibe-gb-tests

RGBDS test cartridges for measuring Game Boy hardware and checking emulators against retail consoles. Each test has its own flashable ROM, hardware observations, expected outputs and reproduction instructions.

| Test | Run on | What it measures | Download |
| --- | --- | --- | --- |
| [OAM DMA Survey](roms/oam-dma-survey/) | Game Boy Color and Game Boy Advance in CGB mode | Sprite-search and drawing timing when a transfer to sprite memory overlaps rendering | [v2 verdict ROM](dist/oam-dma-survey-v2.gbc) · [v1 measurement ROM](dist/oam-dma-survey-v1.gbc) |

## Run and report a result

Choose a test from the table and follow its guide. Record the ROM version, console revision if known, and the reported values. Each guide explains the display, serial output, controls and evidence behind its expectations. The distributed images have [SHA-256 checksums](dist/SHA256SUMS).

## Build the suite

Install RGBDS 1.0.4, GNU Make and Python 3. Run these commands at the repository root.

```sh
make -j
make verify-release
```

The default target builds all registered cartridges into `build/`, together with linker maps and debugger symbols. Individual images can also be built directly, for example `make build/oam-dma-survey-v2.gbc`. The release check runs each cartridge's checks, compares each build with its flash image and verifies the distribution checksums.

## Add a test

1. Create `roms/<test>/` with an RGBDS entry point, a README and a `rom.mk`. GNU Make discovers that file automatically. Register the image names in `ROMS`, set the object target's `SOURCE`, declare any generated assets as prerequisites, and set the image target's `HEADER` flags. Add a validation target to `CHECKS`. The [survey build file](roms/oam-dma-survey/rom.mk) shows how two versions share one source.
2. Keep the experiment, hardware expectations and test-specific validators together. Shared assembly in [lib](lib/) provides link output, hexadecimal and text rendering, and CRC-16. Include just the routines used by the cartridge. RGBDS records source and asset dependencies during assembly.
3. Document the setup, measured hardware revisions and output format. Supply example screenshots and an externally observable verdict where the measurements support one. Keep unmeasured configurations distinguishable in the documentation.
4. Add the release image to `dist/`, append its SHA-256 to `dist/SHA256SUMS`, run `make verify-release`, and add the test to the table above. Keep earlier images identifiable so existing hardware reports remain reproducible.
