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
# Unlike `gh release view`, this does not find a draft left by an interrupted upload.
gh api --silent "repos/${GH_REPO}/releases/tags/${tag}" && exit 0

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
curl -fsSL -o "${tmp}/${file}" "${homepage}download/${file}"
shasum -a 256 --check <<<"${sha256}  ${tmp}/${file}"

# The LGPL requires clear directions to the sources of the bundled libraries.
gh release create "${tag}" "${tmp}/${file}" --notes "Unmodified copy of the file from ${homepage}
The app belongs to its author. The sources of the open source libraries in it are on the same page."
