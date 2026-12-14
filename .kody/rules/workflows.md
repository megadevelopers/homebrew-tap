---
title: "Workflows pin actions and push only from main"
scope: "file"
path: ".github/workflows/*.yml"
severity_min: "high"
---

## Instructions

- Pin every action to a full 40-character commit SHA, with the version in a trailing comment. Flag a tag or branch reference such as `@main` or `@v4`. Dependabot updates the SHA and the comment together.
- Keep `permissions: {}` at the top level and grant permissions per job.
- In a tap, `Homebrew/actions/setup-homebrew` checks out the run's commit as local `main`. A step that pushes to `main` must run only when `github.ref == 'refs/heads/main'`. Otherwise a manual run on another branch pushes that branch's commits to `main`.
- Pass a token only to the step that needs it, such as the `token` input of `git-try-push`, not to the whole job.

## Examples

### Bad example

```yaml
- uses: Homebrew/actions/git-try-push@main
  with:
    branch: main
```

### Good example

```yaml
- if: github.ref == 'refs/heads/main'
  uses: Homebrew/actions/git-try-push@9938643fc0d849caeb9950072e7d54294e160eb2 # 2026.12.14.1
  with:
    token: ${{ secrets.GITHUB_TOKEN }}
    branch: main
```
