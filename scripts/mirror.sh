#!/usr/bin/env bash
# Usage: scripts/mirror.sh <token>
# Copies the cask's download from the author's site to the GitHub release that the cask's url points to.
# Does nothing if the release exists or the cask downloads from the author's site.
set -euo pipefail

cask="$(brew info --cask --json=v2 "megadevelopers/tap/$1")"
url="$(jq -r '.casks[0].url' <<<"${cask}")"
sha256="$(jq -r '.casks[0].sha256' <<<"${cask}")"
homepage="$(jq -r '.casks[0].homepage' <<<"${cask}")"
[[ "${url}" == https://github.com/megadevelopers/* ]] || exit 0

IFS=/ read -r _ _ _ owner repo _ _ tag file <<<"${url}"
export GH_REPO="${owner}/${repo}"
gh release view "${tag}" && exit 0

# The LGPL requires the sources of the bundled libraries next to the app.
page="$(curl -fsSL "${homepage}")"
sources="$(grep -oE "ilyabirman-$1-[^\"]*-sources\.zip" <<<"${page}" | sort -V | tail -n 1)"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
curl -fsSL -o "${tmp}/${file}" "${homepage}download/${file}"
shasum -a 256 --check <<<"${sha256}  ${tmp}/${file}"
curl -fsSL -o "${tmp}/${sources}" "${homepage}download/${sources}"

gh release create "${tag}" "${tmp}/${file}" "${tmp}/${sources}" \
  --notes "Unmodified copies of the files from ${homepage}. The app belongs to its author."
