# Contributing

Each experiment lives in `experiments/<subsystem>/<test>/`, with a shared assembly implementation, guide, build registration in `rom.mk`, reference observations and relevant validators. Add lightweight entry points under `measure/<subsystem>/<test>/` and `verify/<subsystem>/<test>/`. Keep timing code shared. Choose the primary subsystem according to the behavior being tested; use manifest tags for cross-subsystem behavior.

A measurement ROM collects observations without assuming uncharacterized hardware behaves like a known model. A verification ROM checks expectations established on hardware. Document observed revisions, initialization, calibration, completion, the raw result and what constitutes a pass. Do not represent emulator predictions as physical observations. Preserve measured data and evidence even when expectations evolve.

Register each ROM in the experiment's Make fragment, including the entry point, header flags and any dependencies. Add a manifest entry for each image and a validation target to CHECKS. Include a stable ID, role, subsystem, compatible models, known verified revisions, output protocol, timeout and any manual or framebuffer checks. Keep existing ROM filenames and versions stable unless behavior changes.

Run `make check` and `make verify-release` before submitting a PR. Never commit generated ROMs, symbol files, maps or release archives. CI builds on pushes and PRs; version tags publish separate verification and measurement archives. Preserve historical ROM hashes and commit references for reproducibility.
