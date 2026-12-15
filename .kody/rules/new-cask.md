---
title: "A new cask comes with its README rows, icon and audit exception"
scope: "pull-request"
severity_min: "medium"
---

## Instructions

When a pull request adds a file under `Casks/`, check that the same pull request also:

- Adds a row for the app to the apps table in both the English and the Russian section of `README.md`.
- Puts each new row in alphabetical order of the app's name: by the English alphabet in the English table, by the Russian alphabet in the Russian table.
  The two tables can list the apps in different orders, which is expected.
- Adds the app icon as `assets/<token>.png`.
- Adds `"<token>": "all"` to `audit_exceptions/signing_audit_skiplist.json` if, and only if, the cask clears the quarantine flag in `postflight_steps`, which means the app is not notarized.
- Names a not notarized app in the Gatekeeper section of `README.md`, in both languages.
- Updates the list of assumptions in `CONTRIBUTING.md` if `scripts/bump.sh` changes to support the new app.
