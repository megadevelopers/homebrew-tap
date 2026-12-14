# Adding an app

Each app is one cask in `Casks/<token>.rb`.
The daily `bump` workflow updates every cask in that folder with `scripts/bump.sh`.
Each cask gets its own job, so a broken cask does not stop the others.
A manual run on a branch other than `main` checks the casks but pushes nothing.

## Write the cask

Use `seret.rb` as the template. `scripts/bump.sh` relies on these assumptions about the author's site:

- The `homepage` links to `ilyabirman-<token>-<version>.zip`.
- The zip is at `<homepage>download/ilyabirman-<token>-<version>.zip`.
- The zip holds one `.app`. Its `CFBundleShortVersionString` equals `<version>` in the file name.
- The author raises `CFBundleVersion` whenever a zip is re-uploaded under the same name.

`version` is `"<CFBundleShortVersionString>,<CFBundleVersion>"`.
The `url` builds the file name from `version.csv.first`.
Keep the `livecheck` block from `seret.rb`, so `brew livecheck` and `brew audit` agree with `version`.

If the first three assumptions break, the bump workflow fails on `bump.sh` or on `brew audit`, and the cask stays unchanged.

## Allow apps that are not notarized

`brew audit` fails on apps that Gatekeeper rejects.
For such an app, add its token to `audit_exceptions/signing_audit_skiplist.json`:

```json
{
  "seret": "all",
  "<token>": "all"
}
```

Then add the `postflight_steps` block from `seret.rb` and explain the Gatekeeper behaviour in `README.md`.

## Check the cask locally

```sh
brew style Casks/<token>.rb
brew audit --cask --new --online megadevelopers/tap/<token>
brew install --cask megadevelopers/tap/<token>
scripts/bump.sh <token>
```

## Add the app to the README

Extract the icon from the app bundle:

```sh
sips -s format png -Z 256 /Applications/<App>.app/Contents/Resources/AppIcon.icns --out assets/<token>.png
```

Add a row to the apps table in both the English and the Russian section.
