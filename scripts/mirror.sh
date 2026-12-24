#!/usr/bin/env bash
# Usage: scripts/mirror.sh <tag> <file> <homepage>
# Copies a file from the author's site to a GitHub release. Does nothing if the release exists.
set -euo pipefail

# Unlike `gh release view`, this does not find a draft left by an interrupted upload.
gh api --silent "repos/{owner}/{repo}/releases/tags/$1" && exit 0

# The LGPL requires clear directions to the sources of the bundled libraries.
gh release create "$1" "$2" --notes "Unmodified copy of the file from $3
The app belongs to its author. The sources of the open source libraries in it are on the same page."
