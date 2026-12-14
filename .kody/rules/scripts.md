---
title: "Scripts stay small and Bash only"
scope: "file"
path: "scripts/*.sh"
severity_min: "medium"
---

## Instructions

The maintainer wants as little code as possible in `scripts/`.

- Use Bash and the tools that come with macOS or Homebrew, such as `curl`, `sed`, `unzip`, `hdiutil`, `shasum` and `brew`. Flag any use of Perl.
- Use the macOS (BSD) forms of the tools, for example `sed -i ''`, because the scripts run on macOS runners and on Macs.
- Keep the scripts clean under `shellcheck -o all`.
- Flag a change that adds code without need: a longer way to do what a shorter line already does, or a check for a case that cannot happen.

## Examples

### Bad example

```bash
perl -pi -e "s/^  version \".*\"/  version \"${version}\"/" "${cask}"
```

### Good example

```bash
sed -i '' -E "s/^  version \".*\"/  version \"${version}\"/" "${cask}"
```
