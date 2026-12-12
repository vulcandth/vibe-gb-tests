# Contributing

## Add or change a test

1. Put one hardware question in `tests/<subsystem>/<name>/`. Keep both ROMs in that directory. The [window test](tests/ppu/window_wx_trigger_timing/) is a complete example.
2. Start with `measure.asm`. Put the timed instructions in shared source, and document the setup, controls and raw output in the directory README. Register the image in `rom.mk` and [tests.json](tests.json). Add a validation target to `CHECKS`.
3. Record the measurement ROM hash, console revision, exact readings and evidence. Keep emulator predictions separate. A new observation is useful even when it disagrees with a reference.
4. Once there is hardware evidence, add `verify.asm` using the same timing code. Check only the fields observed on hardware. Send a bounded serial verdict and provide reference pictures where pixels matter. Document how to reproduce a pass and what a failure looks like.
5. Add the test to the root table. Keep the short guide beside the code and put exploratory notes or historical comparisons in [dev/](dev/).

The manifest records the stable ID, role, ROM revision, model support, measured profiles, output protocol, timeout and expected results. For interactive checks the first image is `framebuffer`. Each item in `steps` names a button to press and release, then the next image to compare. The package builder resolves those paths inside the archive.

Run `make check` and `make verify-release`. Compare hashes before and after a refactor. Keep published IDs, filenames, behavior and evidence reproducible. Explain any changed hash. Commit source and references only. Leave generated ROMs, symbol files, maps and archives out of Git.

## Third-party code and licensing

Write original code wherever possible. Do not copy code from other projects merely for convenience. Copying or adapting third-party code is permitted only when genuinely necessary, its provenance and license are verified, and its license is compatible with distribution of this MIT-licensed project. If compatibility or permission is uncertain, do not incorporate the code.

Before including any copied or adapted code, record the upstream project, source URL, version or commit, affected files, original copyright notices, and complete applicable license text in `THIRD_PARTY_LICENSES.md`. Preserve all upstream notices and satisfy any additional license obligations. Add explicit attribution inline at the copied or adapted code, identifying the upstream source and license and referring to the third-party license record. Neither the project-level MIT license nor a repository-level citation substitutes for inline attribution or upstream licensing requirements.

These requirements apply to every contribution, including AI-assisted contributions, and must be satisfied before a PR is submitted. Reviewers must reject contributions that do not meet them.
