# Contributor guidance for agents

Follow [CONTRIBUTING.md](CONTRIBUTING.md), including the requirements for original code, license checks, notices, inline attribution and the third-party license record.

- Keep the measurement and verification entry points beside their shared code in `tests/<subsystem>/<name>/`. A new test can start with measurement alone.
- Base verification on physical observations. Never change an expectation to make an emulator pass. Distinguish photos, reports, reconstructed images and emulator predictions.
- Update the test guide, root tables, `tests.json` and `rom.mk` together when adding a ROM. Keep development history in `dev/`.
- Run `make verify-release` before submitting changes. Preserve timing and ROM bytes during refactors. Compare hashes against the previous build.

## Publishing a release

Suite versions in `VERSION` follow SemVer. Use a patch for compatible corrections, a minor release for new tests or profiles, and a major release for incompatible changes to IDs, filenames, archive layouts, protocols or expectations. ROM revisions are independent. Preserve the earlier evidence and identifiers when superseding a test.

1. Update `VERSION` and describe compatibility and changed hashes in the release PR.
2. Run `make clean` and `make -j verify-release`. Inspect both archives and manifests. Check CI.
3. Only when publication is requested, tag the reviewed main commit with an annotated `v<version>` matching `VERSION` and push that tag.
4. Verify both GitHub release assets. Never overwrite an existing release.
