#!/bin/bash
# Usage: scripts/update-cask.sh <cask-file> <version> <sha256>
# Sets version and sha256 in a Homebrew cask file and verifies the result.
# Used by the release workflow; can also be run locally against a tap clone.
set -euo pipefail

if [[ $# -ne 3 ]]; then
    echo "Usage: $0 <cask-file> <version> <sha256>" >&2
    exit 2
fi

cask="$1"
version="$2"
sha="$3"

if [[ ! -f "$cask" ]]; then
    echo "Cask file not found: $cask" >&2
    exit 1
fi
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Not a plain version (x.y.z): $version" >&2
    exit 2
fi
if [[ ! "$sha" =~ ^[0-9a-f]{64}$ ]]; then
    echo "Not a SHA-256 (64 lowercase hex characters): $sha" >&2
    exit 2
fi

for key in version sha256; do
    count=$(grep -Ec "^ *${key} \"" "$cask" || true)
    if [[ "$count" -ne 1 ]]; then
        echo "Expected exactly one '$key' line in $cask, found $count" >&2
        exit 1
    fi
done

sed -E -i.bak \
    -e "s/^( *version \").*(\")\$/\1${version}\2/" \
    -e "s/^( *sha256 \").*(\")\$/\1${sha}\2/" \
    "$cask"
rm -f "$cask.bak"

if ! grep -Eq "^ *version \"${version}\"\$" "$cask"; then
    echo "version line was not updated in $cask" >&2
    exit 1
fi
if ! grep -Eq "^ *sha256 \"${sha}\"\$" "$cask"; then
    echo "sha256 line was not updated in $cask" >&2
    exit 1
fi

echo "Cask updated: version $version"
