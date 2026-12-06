#!/usr/bin/env bash
# Writes the version + sha256 of dist/TextPeek-<version>.zip into Casks/textpeek.rb
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${VERSION:-$(cat VERSION)}"
ZIP="dist/TextPeek-$VERSION.zip"
SHA=$(shasum -a 256 "$ZIP" | cut -d' ' -f1)
sed -i '' -E "s/^  version \".*\"/  version \"$VERSION\"/; s/^  sha256 \".*\"/  sha256 \"$SHA\"/" Casks/textpeek.rb
echo "Casks/textpeek.rb → $VERSION $SHA"
