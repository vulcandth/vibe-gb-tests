# Contributing

Each experiment lives in `experiments/<subsystem>/<test>/`, with a shared assembly implementation, guide, build registration in `rom.mk`, reference observations and relevant validators. Add lightweight entry points under `measure/<subsystem>/<test>/` and `verify/<subsystem>/<test>/`. Keep timing code shared. Choose the primary subsystem according to the behavior being tested; use manifest tags for cross-subsystem behavior.

A measurement ROM collects observations without assuming uncharacterized hardware behaves like a known model. A verification ROM checks expectations established on hardware. Document observed revisions, initialization, calibration, completion, the raw result and what constitutes a pass. Do not represent emulator predictions as physical observations. Preserve measured data and evidence even when expectations evolve.

Register each ROM in the experiment's Make fragment, including the entry point, header flags and any dependencies. Add a manifest entry for each image and a validation target to CHECKS. Include a stable ID, role, subsystem, compatible models, known verified revisions, output protocol, timeout and any manual or framebuffer checks. Keep existing ROM filenames and versions stable unless behavior changes.

Run `make check` and `make verify-release` before submitting a PR. Never commit generated ROMs, symbol files, maps or release archives. CI builds on pushes and PRs; version tags publish separate verification and measurement archives. Preserve historical ROM hashes and commit references for reproducibility.

## Third-party code and licensing

Write original code wherever possible. Do not copy code from other projects merely for convenience. Copying or adapting third-party code is permitted only when genuinely necessary, its provenance and license are verified, and its license is compatible with distribution of this MIT-licensed project. If compatibility or permission is uncertain, do not incorporate the code.

Before including any copied or adapted code, record the upstream project, source URL, version or commit, affected files, original copyright notices, and complete applicable license text in `THIRD_PARTY_LICENSES.md`. Preserve all upstream notices and satisfy any additional license obligations. Add explicit attribution inline at the copied or adapted code, identifying the upstream source and license and referring to the third-party license record. Neither the project-level MIT license nor a repository-level citation substitutes for inline attribution or upstream licensing requirements.

These requirements apply to every contribution, including AI-assisted contributions, and must be satisfied before a PR is submitted. Reviewers must reject contributions that do not meet them.

## Releases

Follow the [semantic versioning and release policy](docs/releases.md) when preparing a release. Update `VERSION` and record any changed ROM hashes or compatibility impact in the release notes.
