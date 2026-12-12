# Contributor guidance for agents

Follow CONTRIBUTING.md. Keep hardware observations distinct from emulator predictions; never change a verification expectation just to make an emulator pass. Preserve timing and ROM bytes when performing structural refactors. Validate all registered ROMs and release packages before proposing changes.

Do not copy or adapt code from another project unless it is genuinely necessary and the verified license is compatible with this project's MIT license. Record the full applicable license and provenance in `THIRD_PARTY_LICENSES.md`, with explicit inline attribution at the copied code, before submitting changes. Follow the third-party code requirements in CONTRIBUTING.md without exception.

## Layout and releases

Keep both ROM entry points with their shared code under `tests/<subsystem>/<name>/`. New tests can start with measurement alone. Keep development history in `dev/`. Update the root test and emulator tables, the local guide, the manifest and build registration together.

Suite versions use SemVer. Use a patch for compatible corrections, a minor release for new tests or profiles, and a major release for incompatible IDs, filenames, archive layouts, protocols or expectations. ROM revisions are independent. Preserve the old evidence and identifiers when a new revision supersedes an existing test.

For a release, update VERSION and summarize compatibility and changed hashes in the release PR. Run `make clean` then `make -j verify-release`. Check both manifests, archives and CI. Tag the reviewed main commit with an annotated `v<version>` tag matching VERSION only when release publication is requested. Push that tag and verify the two GitHub release assets. Never overwrite an existing release.
