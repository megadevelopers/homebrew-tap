#!/usr/bin/env bash
# Usage: scripts/bump.sh <token>
# Sets version and sha256 in Casks/<token>.rb from the newest zip on the cask's homepage.
set -euo pipefail

cask="Casks/$1.rb"
homepage="$(sed -nE 's/^  homepage "(.*)"/\1/p' "${cask}")"
page="$(curl -fsSL "${homepage}")"
file="$(grep -oE "ilyabirman-$1-[0-9.]+\.zip" <<<"${page}" | sort -V | tail -n 1)"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
curl -fsSL -o "${tmp}/app.zip" "${homepage}download/${file}"
unzip -p "${tmp}/app.zip" '*.app/Contents/Info.plist' >"${tmp}/Info.plist"

short="$(plutil -extract CFBundleShortVersionString raw -o - "${tmp}/Info.plist")"
build="$(plutil -extract CFBundleVersion raw -o - "${tmp}/Info.plist")"
sha256="$(shasum -a 256 "${tmp}/app.zip" | cut -d ' ' -f 1)"

sed -i '' -E "s/^  version \".*\"/  version \"${short},${build}\"/; s/^  sha256 \".*\"/  sha256 \"${sha256}\"/" "${cask}"
echo "${short},${build}"
