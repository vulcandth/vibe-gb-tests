# vibe-gb-tests

Game Boy and Game Boy Color test ROMs for emulator developers and hardware researchers. Verification expectations are grounded in observations from retail hardware.

## Download and run

Download the [latest release](https://github.com/vulcandth/vibe-gb-tests/releases/latest). Choose the **verify** archive to check emulation, or the **measure** archive to collect new hardware observations. No assembler is needed to use the prebuilt ROMs.

Extract the archive, select a ROM for the appropriate hardware revision and boot it in your emulator or on a flash cartridge. Follow the test guide for the expected screen, serial result and any additional checks. An unmeasured revision is not an established failure.

## Test suites

- [PPU verification](verify/ppu/) — rendering, sprite selection and timing.
- [PPU measurement](measure/ppu/) — raw observations for the same experiments.

See [result interpretation](docs/results.md) for the verdict conventions. The [experiment guides](experiments/ppu/) describe the measurements, limitations, expected values and output formats. Each release includes a machine-readable manifest and SHA-256 checksums. Some tests require both a serial verdict and a framebuffer check; the manifest distinguishes these.

## Building from source

Install RGBDS 1.0.4, GNU Make and Python 3. Run `make -j` to build all ROMs, `make check` to validate them, and `make verify-release` to produce and check the release archives. Generated files are under `build/` and `dist/`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for test authoring, hardware evidence and release conventions. Licensed under the [MIT License](LICENSE).
