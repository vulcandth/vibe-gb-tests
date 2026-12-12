# Contributing

## Report a hardware result

Include the ROM filename and SHA-256, console model and revision, and exactly what appeared on screen or went over serial. The build ZIP includes `SHA256SUMS`.

For visual tests, include the whole LCD and say which buttons you pressed. If the revision is uncertain, report what you know. Keep unexpected values and any calibration errors.

Emulator reports should also name the emulator build, selected model and boot ROM setting. Keep these results separate from console measurements.

## Add a test

Keep each test focused on one hardware behavior. A convenience cart may run several standalone measurements from the same sources. Keep their verifiers separate.

Start with one directory under `tests/<subsystem>/<name>/`. The [window test](tests/ppu/window_wx_trigger_timing/) shows how a single test can produce two ROMs.

1. **Measure first.** Put the timed code in `main.asm` or its includes. Use `measure.asm` as the entry point. Explain what changes between trials, what stays fixed and how to read the output.
2. **Register the build.** Add `rom.mk` in the same directory. The root Makefile includes it automatically. Register the image in `ROMS` and a validation target in `CHECKS`. Add one [tests.json](tests.json) entry per ROM.
3. **Record the evidence.** Put console readings, the measurement ROM hash or a link to it, and any limits of the evidence in the test guide. Put long comparisons and development history in [dev/](dev/).
4. **Add verification when you have console results.** Use `verify.asm` to select the checks while keeping the timing code shared. Check only observed behavior. Document pass, failure and timeout. Provide a serial verdict where possible and reference pictures for checks that need the LCD. Explain how the pictures were made.
5. **Update the [test list and comparison](README.md).** Include the hardware revisions and emulator builds you ran.

### Manifest and checks

`tests.json` describes each ROM’s ID, role, revision, supported models, measured profiles, protocol and timeout. For verifiers, `expected` gives the result per model.

- `serial` omits the final LF.
- `framebuffer` names the first picture to check, if required.
- `steps` lists any additional pictures in order. Press and release the button for each step before comparing its picture.

Run `make verify-release`. It includes `make check`. The [packager](tools/package.py) writes a `manifest.json` for each ZIP. ROM and framebuffer paths are relative to the ZIP root. Guide paths refer to this repository.

Run the affected ROMs separately to check behavior. Compare hashes before and after a refactor. Preserve published IDs, filenames and results. Explain any changed hash. Commit source and references only. Keep generated ROMs, symbols, maps and archives out of Git.

## Third-party code and licensing

Prefer original code. Only copy or adapt third-party code when necessary, after verifying its origin, license and compatibility with distribution under this project’s MIT license. Leave it out if any of those points are uncertain.

Before submitting a PR, record the project, source URL, version or commit, affected files, original copyright notices and complete applicable license text in `THIRD_PARTY_LICENSES.md`. Keep upstream notices and meet all other license obligations. Credit the source and license beside each copied or adapted section and link to the license record there.

These requirements cover all contributions, including AI-assisted work. Reviewers must reject contributions that do not meet them.
