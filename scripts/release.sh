#!/usr/bin/env bash
# Build a tested, versioned source distribution. No network, no push.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VERSION="$(tr -d '[:space:]' < VERSION)"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Invalid VERSION: $VERSION" >&2; exit 1; }
TAG="v$VERSION"
DIST="$ROOT/dist"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Building $TAG"
echo "  syntax check..."
bash -n tdl
echo "  version check..."
[[ "$(./tdl --version)" == "tdl NEXUS v$VERSION" ]] || { echo "tdl --version mismatch" >&2; exit 1; }
echo "  installer check..."
./setup.sh --help >/dev/null

echo "  collecting source files..."
mkdir -p "$TMP/tree" "$DIST"
while IFS= read -r f; do
  [[ "$f" == dist/* ]] && continue
  # The demo video ships as a GitHub Release asset, not inside source archives.
  if [[ "$f" == docs/demo/*.mp4 ]]; then continue; fi
  mkdir -p "$TMP/tree/$(dirname -- "$f")"
  cp -p -- "$f" "$TMP/tree/$f"
done < <(git ls-files --cached --others --exclude-standard)

ARCHIVE="tdl-nexus-$TAG"
tar -czf "$DIST/$ARCHIVE.tar.gz" -C "$TMP/tree" .
python3 - "$TMP/tree" "$DIST/$ARCHIVE.zip" <<'PY'
import os, sys, zipfile
root, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for base, _, files in os.walk(root):
        for name in files:
            p = os.path.join(base, name)
            z.write(p, os.path.relpath(p, root))
PY

(cd "$DIST" && sha256sum "$ARCHIVE.tar.gz" "$ARCHIVE.zip" > SHA256SUMS)

# Release notes = the matching CHANGELOG section
python3 - "$TAG" CHANGELOG.md > "$DIST/RELEASE_NOTES-$TAG.md" <<'PY'
import sys
tag, path = sys.argv[1].lstrip("v"), sys.argv[2]
lines = open(path, encoding="utf-8").read().splitlines()
start = next((i for i, l in enumerate(lines) if l.strip().startswith(f"## [{tag}]")), None)
if start is None:
    sys.exit(1)
end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## [")), len(lines))
print("\n".join(lines[start:end]).strip())
PY
[[ -s "$DIST/RELEASE_NOTES-$TAG.md" ]] || cp CHANGELOG.md "$DIST/RELEASE_NOTES-$TAG.md"

echo "  verifying tarball..."
mkdir -p "$TMP/verify"
tar -xzf "$DIST/$ARCHIVE.tar.gz" -C "$TMP/verify"
bash -n "$TMP/verify/tdl"

echo ""
echo "Built:"
ls -lh "$DIST/$ARCHIVE.tar.gz" "$DIST/$ARCHIVE.zip" "$DIST/SHA256SUMS" "$DIST/RELEASE_NOTES-$TAG.md"
echo ""
echo "Verify with: (cd dist && sha256sum -c SHA256SUMS)"
