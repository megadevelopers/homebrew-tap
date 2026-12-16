# Adding an app

Each app is one cask in `Casks/<token>.rb`.
The daily `bump` workflow updates every cask in that folder with `scripts/bump.sh`.
Each cask gets its own job, so a broken cask does not stop the others.
A manual run on a branch other than `main` checks the casks but pushes no commits.
On any branch, it creates a [release](#download-from-a-github-release) that a cask needs and that does not exist yet.

## Write the cask

Use `wake-up-soon.rb` as the template, or `bell.rb` if the file name has no version.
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
Keep the `livecheck` block from the template, so `brew livecheck` and `brew audit` agree with `version`.

If the first three assumptions break, the bump workflow fails on `bump.sh` or on `brew audit`, and the cask stays unchanged.

## Download from a GitHub release

When the author uploads a new build under the same file name, the cask's `sha256` is wrong until the next `bump`, and the install fails.
To avoid that, `seret.rb` downloads a copy from this repository's releases.

In the `bump` workflow, `bump.sh` downloads the author's file, creates the release with `scripts/mirror.sh` and only then updates the cask.
On your computer, `bump.sh` updates the cask but does not create a release.
The release description says that the sources of the bundled open source libraries are on the `homepage`.
The LGPL requires that, so check that the author publishes them there.
If the author uploads a new build and does not raise `CFBundleVersion`, the workflow fails, because the release for that version already exists.

To do the same for another app:

1. Get the author's permission to redistribute the files.
2. Add the cask with the author's `url` first. `brew audit --new` rejects downloads from a GitHub repository with few stars.
3. In a second pull request, copy the `url` and the `livecheck` block from `seret.rb`. The `livecheck` block reads the version from the release tags.
4. Run the `bump` workflow on that branch. It creates the release, and without it the tests fail.

## Allow apps that are not notarized

`brew audit` fails on apps that Gatekeeper rejects.
For such an app, add its token to `audit_exceptions/signing_audit_skiplist.json`:

```json
{
  "bell": "all",
  "<token>": "all"
}
```

Then add the `postflight_steps` block from `bell.rb` and explain the Gatekeeper behaviour in `README.md`.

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
