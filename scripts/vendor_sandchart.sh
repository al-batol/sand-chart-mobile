#!/usr/bin/env bash
# Copies the Sandchart core crates from upstream into third_party/sandchart.
#
#   scripts/vendor_sandchart.sh <full commit sha>
#
# Only the crates the mobile app builds on are kept (core, data, store, engine,
# indicators, plus the indicators/ guest workspace for the built-in wasm). The
# licence files are copied unchanged. The upstream workspace Cargo.toml is
# reduced to those members; everything else in it is kept as is.
# (This repository uses SHA-256 objects, so a git submodule of the SHA-1
# upstream is not possible.)
set -euo pipefail
cd "$(dirname "$0")/.."

sha="${1:?usage: $0 <full upstream commit sha>}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

git clone --quiet https://github.com/kennnyz/sandchart "$tmp/src"
git -C "$tmp/src" checkout --quiet "$sha"

dest=third_party/sandchart
rm -rf "$dest"
mkdir -p "$dest/crates"
for c in core data store engine indicators; do
  git -C "$tmp/src" archive --format=tar "$sha" "crates/$c" | tar -x -C "$dest"
done
git -C "$tmp/src" archive --format=tar "$sha" indicators LICENSE-MIT LICENSE-APACHE README.md Cargo.toml \
  | tar -x -C "$dest"

python3 - "$dest/Cargo.toml" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p).read()
s = re.sub(r'members = \[[^\]]*\]',
           'members = ["crates/core", "crates/store", "crates/data", "crates/engine", "crates/indicators"]',
           s, count=1)
open(p, 'w').write(s)
PY

cat > "$dest/VENDORED.md" <<MD
# Vendored Sandchart core

Upstream: https://github.com/kennnyz/sandchart
Commit: $sha
Licence: MIT OR Apache-2.0 (LICENSE-MIT, LICENSE-APACHE, unchanged)

Copied by \`scripts/vendor_sandchart.sh\`. Do not edit these files here: propose
changes upstream, then re-vendor at the new commit in a PR of its own.
Local change: \`Cargo.toml\` workspace members reduced to the crates kept here.
MD
echo "vendored $sha into $dest"
