---
title: "Casks follow the tap's recipe conventions"
scope: "file"
path: "Casks/*.rb"
severity_min: "high"
---

## Instructions

The daily `bump` workflow updates every cask with `scripts/bump.sh`, which rewrites only the `version` and `sha256` lines. Check that a cask:

- Has a `livecheck` block with `url :url` and `strategy :extract_plist`, so that `brew livecheck` and `brew audit --online` agree with `version`.
  A cask that downloads from this repository's releases, such as `seret.rb`, reads the version from the release tags with `strategy :git` instead.
- Builds the download file name from `version.csv.first` when the author's file name contains a version.
- Ends the `url` with `?v=#{version}` when the author's file name has no version, and keeps a real `sha256`. Flag `sha256 :no_check`: this tap always verifies downloads.
- Writes `version` and `sha256` on single lines as `version "..."` and `sha256 "..."`, because `bump.sh` edits them with `sed`.
- Clears the quarantine flag in `postflight_steps` only for an app that is not notarized. A notarized app must not have this block.
- Installs an `app`, not a `pkg` or an `installer`. Flag `pkg` and `installer`: they run the author's code, and the `bump` workflow installs each updated cask in a job that can push to `main`.

## Examples

### Bad example

```ruby
url "https://ilyabirman.net/bell/download/ilyabirman-bell.zip"
sha256 :no_check
```

### Good example

```ruby
url "https://ilyabirman.net/bell/download/ilyabirman-bell.zip?v=#{version}"
sha256 "3905010d7417f0b254aee72109b610f6a6703f585611dab269a22765090eddd5"
```
