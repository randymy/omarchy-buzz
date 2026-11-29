# Helper release archive pins

`fetch` trusts `RELEASE_ARCHIVE_SHA256` in the reviewed installer source, not
hashes obtained from GitHub at installation time. Pins bind the complete gzip
archive (binary, scripts, units and metadata) to the marketplace-reviewed
checkout. The same in-memory archive bytes are hashed and parsed before any
version probe or installation. Local `install` remains a separate, explicitly
trusted build path; `verify-package` remains a non-executing build check.

## 0.0.30 provenance

The November 29, 2026 pinning change retains helper version 0.0.30 and its
existing binaries. No Rust, packaged script or unit changed.

- Source: `e40ce8190f62e1b6d5f990bf65dade33b60a15de`.
- Build: [release workflow 37521522607](https://github.com/randymy/omarchy-buzz/actions/runs/37521522607).
- Assets: [release v0.0.30](https://github.com/randymy/omarchy-buzz/releases/tag/v0.0.30), release ID `405090701`.
- ARM64 archive asset `616504099`, 6,826,425 bytes; SHA-256
  `886c1a1d450f7b937081d9fa393742465f5e994cd18c99d419faa4b5685c0d7e`.
- x86-64 archive asset `616504106`, 7,022,538 bytes; SHA-256
  `5b5137fd01b7061bd16fd755ad26f20e29cf45f64ecb6aaf2a8c6af578d64c22`.

Both archives were downloaded as data and hashed locally. Their hashes matched
GitHub's asset digests and their sidecars; `read_package` passed for each
architecture, and the binary hashes matched each `build-<arch>.json`, which
names the source and run above. Neither downloaded binary was executed.
These are observations used to propose fixed pins, not independent proof of
build provenance. Reviewers must accept the pinned bytes and build evidence.
Once committed, replacing a release asset or its sidecar cannot update a pin.

## Subsequent releases

1. Build from a fixed source commit with the existing manual release workflow;
   review the build, tests, notices and source identity for both architectures.
2. Download the resulting archives as data. Run `scripts/verify-package` on
   the complete build artifacts and compare the release archives with those
   reviewed artifacts. Compute SHA-256 locally; do not just trust a replacement
   asset's newly downloaded checksum.
3. Add the version/architecture archive hashes to `RELEASE_ARCHIVE_SHA256` in
   a separate reviewed source commit, with the build and asset provenance.
   Keep helper/manifest versions and packaged scripts consistent with the
   artifacts. If packaged code changes, build new artifacts and review new pins.
4. Test pinned archive validation and the offline installer/packaging suites.
   Submit the commit containing the pins for marketplace update verification.
   Users need that checkout, not the earlier build tag's installer.

An unpinned new version is deliberately unavailable through `fetch` until this
review is complete. Do not automatically learn pins at runtime or from a release
sidecar, and do not silently replace pins for a rebuilt archive under an old tag.
