# Releases

## Versioning

- Versions follow SemVer: `MAJOR.MINOR.PATCH`, stored in `VERSION`.
- The same number lives in `tdl` (`TDL_VERSION`) and `CHANGELOG.md`.
- Tags are `v<version>`, e.g. `v3.0.0`.

Current version: **3.0.0** (first public release, staged — not yet tagged/pushed).

## What a release contains

The 40 MB demo video lives at `docs/demo/tdl-nexus-demo.mp4`. It is committed to
the repo (so the README can embed it) and attached directly to the GitHub Release
as an asset, but is excluded from the source archives so those stay small.

`scripts/release.sh` builds a source distribution in `dist/`:

- `tdl-nexus-v<version>.tar.gz` — all tracked + staged source files
- `tdl-nexus-v<version>.zip` — same content for Windows/zip users
- `SHA256SUMS` — checksums for both archives (also used by TDL's self-update to
  verify a release before installing it)
- `RELEASE_NOTES-v<version>.md` — the matching CHANGELOG entry

Generated pipeline reports (`FORK_REPORT.md`, `SANITIZATION_REPORT.md`), `.git`,
`dist/` itself and ignored files are excluded from the archives.

## Build and test locally

```bash
./scripts/release.sh
```

The script fails closed if any check fails:

1. `VERSION` is non-empty and semver-shaped.
2. `bash -n tdl` passes.
3. `tdl --version` reports the same version as `VERSION`.
4. `setup.sh --help` runs.
5. The built tarball extracts and its `tdl` passes `bash -n` again.

Verify a downloaded archive:

```bash
sha256sum -c SHA256SUMS
tar -xzf tdl-nexus-v3.0.0.tar.gz
cd tdl-nexus-v3.0.0 && ./setup.sh --dir /tmp/tdl-test
```

## Publishing a release (requires the repo to be public first)

```bash
# after the single commit is pushed to main
git tag -a v3.0.0 -m "TDL NEXUS v3.0.0"
git push origin v3.0.0
```

The `.github/workflows/release.yml` workflow then rebuilds the distribution,
repeats the checks and attaches the `dist/` assets to a GitHub Release via `gh`.
Manual equivalent:

```bash
./scripts/release.sh
gh release create v3.0.0 dist/* --verify-tag --generate-notes
```

**Nothing has been pushed or tagged yet** — the release is prepared locally in
staging per the open-source pipeline gate.

## Release checklist

- [ ] `VERSION`, `tdl` `TDL_VERSION` and `CHANGELOG.md` agree
- [ ] `bash -n tdl` passes
- [ ] One real download tested into a throwaway `TDL_BASE`
- [ ] `setup.sh` tested from a clean directory
- [ ] Sanitizer report is PASS with 0 unreadable files
- [ ] Single commit, clean worktree
- [x] Demo video present in `docs/demo/tdl-nexus-demo.mp4`
