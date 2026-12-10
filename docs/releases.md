# Release policy

The suite uses [Semantic Versioning](https://semver.org/) (`MAJOR.MINOR.PATCH`), starting at `1.0.0`. Git tags use a `v` prefix, for example `v1.0.0`. The public contract includes stable test IDs, ROM filenames and archive layout, manifest schema, verdict/completion protocols, documented hardware applicability and expected results. A release is immutable; historical tags and ROM hashes must remain available.

- **PATCH** (`1.0.0` → `1.0.1`): documentation, build or packaging fixes, and backward-compatible corrections that preserve the documented behavior and expectations of existing tests. Correcting an implementation so it matches its already documented contract is a patch; record any changed ROM hash in release notes.
- **MINOR** (`1.0.0` → `1.1.0`): new tests, new hardware profiles or optional metadata/protocol extensions that do not invalidate existing consumers or established expected results. Deprecations can be announced here but are not removed until a major release.
- **MAJOR** (`1.0.0` → `2.0.0`): incompatible changes to existing test IDs, filenames, archive or manifest contract, verdict protocol, completion semantics, or expected results/hardware applicability that invalidate existing regression baselines. A newly discovered hardware observation that contradicts a previous expected result must be documented and treated as a breaking correction rather than silently changing a verdict. A new experiment revision may be added alongside the old one in a minor release if the old test remains supported.

Experiment revisions are independent of the suite version. Increment the experiment revision when its measurement or verification semantics change. Preserve the original hardware evidence, tested model and ROM identity; never retroactively replace released assets.

## Publishing

1. Review the changes and choose the next semantic version. Update `VERSION` and release notes in the release PR.
2. Run `make clean`, then `make -j verify-release`. Confirm all tests, manifests, hashes and archives are correct and GitHub Actions is green.
3. Merge the reviewed PR into `main`. Create a tag matching `VERSION` on the exact reviewed main commit, e.g. `git tag -a v1.0.0 -m 'Release v1.0.0'` and `git push origin v1.0.0`.
4. The tag-triggered workflow builds the suite, checks the tag against `VERSION`, and publishes both role-specific archives to GitHub Releases. Verify the release assets and checksums. Do not overwrite an existing release.

The initial release is `v1.0.0`; it contains the three existing PPU experiments, each with measurement and verification variants.
