# Adding an app

Each app is one cask in `Casks/<token>.rb`.
The daily `bump` workflow updates every cask in that folder with `scripts/bump.sh`.
Each cask gets its own job, so a broken cask does not stop the others.
A manual run on a branch other than `main` checks the casks but pushes nothing.

## Write the cask

Use `seret.rb` as the template, or `wake-up-soon.rb` for a notarized app in a dmg.
`scripts/bump.sh` relies on these assumptions about the author's site:

- The `homepage` links to `ilyabirman-<token>-<version>.zip` or `.dmg`, or to `ilyabirman-<token>.zip` if the file name has no version.
  The extension is the same as in the cask's `url`, so `bump.sh` ignores a file of the other type.
- The file is in `<homepage>download/`.
- The `.app` from the cask's `app` stanza is at the top level of the zip or dmg. If the file name has a version, the app's `CFBundleShortVersionString` equals it.
- The author raises `CFBundleVersion` whenever a file is re-uploaded under the same name.

`version` is the version that Homebrew reads from the app's `Info.plist`.
Usually it is `"<CFBundleShortVersionString>,<CFBundleVersion>"`.
If `CFBundleVersion` repeats the short version, as Bell's `1` and `1.0` do, Homebrew uses only `<CFBundleShortVersionString>`.
The `url` builds the file name from `version.csv.first`.
If the file name has no version, the `url` ends with `?v=#{version}`, as in `bell.rb`.
The site ignores this parameter, but `brew audit` needs a version in the `url` to accept a `sha256`.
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
Each table is sorted by the app's name in the alphabet of its language, so the two tables can list the apps in different orders.
For example, Bell comes before Seret, and Вейкапсун comes before Колокол.
The app names in the Gatekeeper section follow the same rule.
