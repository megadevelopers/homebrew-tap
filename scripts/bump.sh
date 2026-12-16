#!/usr/bin/env bash
# Usage: scripts/bump.sh <token>
# Sets version and sha256 in Casks/<token>.rb from the newest zip or dmg on the cask's homepage.
# In GitHub Actions, first copies the file to a release if the cask downloads from this repository's releases.
set -euo pipefail

cask="Casks/$1.rb"
homepage="$(sed -nE 's/^  homepage "(.*)"/\1/p' "${cask}")"
ext="$(sed -nE 's/^  url ".*\.(zip|dmg).*"/\1/p' "${cask}")"
app="$(sed -nE 's/^  app "([^"]*)".*/\1/p' "${cask}")"
page="$(curl -fsSL "${homepage}")"
file="$(grep -oE "ilyabirman-$1(-[0-9.]+)?\.${ext}" <<<"${page}" | sort -V | tail -n 1)"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
curl -fsSL -o "${tmp}/${file}" "${homepage}download/${file}"
case "${file}" in
  *.zip) unzip -p "${tmp}/${file}" "${app}/Contents/Info.plist" >"${tmp}/Info.plist" ;;
  *) # .dmg
    hdiutil attach -quiet -nobrowse -readonly -mountpoint "${tmp}/mnt" "${tmp}/${file}"
    trap 'hdiutil detach -quiet "${tmp}/mnt"; rm -rf "${tmp}"' EXIT
    cp "${tmp}/mnt/${app}/Contents/Info.plist" "${tmp}/Info.plist"
    ;;
esac

# The same version that `brew livecheck` and `brew audit` read from the app.
version="$(brew ruby -e 'require "bundle_version"; puts Homebrew::BundleVersion.from_info_plist(ARGV[0]).nice_version' "${tmp}/Info.plist")"
sha256="$(shasum -a 256 "${tmp}/${file}" | cut -d ' ' -f 1)"

# The release comes first, so that the cask never points to a release that does not exist.
if [[ -n "${GITHUB_ACTIONS:-}" ]] && grep -q '^  url "https://github.com/megadevelopers/' "${cask}"; then
  scripts/mirror.sh "$1-${version//,/-}" "${tmp}/${file}" "${homepage}" >&2
fi

sed -i '' -E "s/^  version \".*\"/  version \"${version}\"/; s/^  sha256 \".*\"/  sha256 \"${sha256}\"/" "${cask}"
echo "${version}"
