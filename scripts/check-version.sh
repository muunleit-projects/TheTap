#!/bin/bash
# Usage: scripts/check-version.sh <tag>
# Fails unless the tag, without "v" and without anything after a hyphen,
# equals MARKETING_VERSION in project.yml.
# Used by the release workflow; can also be run locally.
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <tag>" >&2
    exit 2
fi

tag="$1"
version="${tag#v}"
version="${version%%-*}"
project_file="$(dirname "$0")/../project.yml"
expected=$(sed -n 's/^ *MARKETING_VERSION: *"\([^"]*\)" *$/\1/p' "$project_file")

if [[ -z "$expected" ]]; then
    echo "MARKETING_VERSION not found in project.yml" >&2
    exit 1
fi
if [[ "$version" != "$expected" ]]; then
    echo "Version mismatch: tag $tag means $version, project.yml has $expected" >&2
    exit 1
fi

echo "Version OK: $version"
