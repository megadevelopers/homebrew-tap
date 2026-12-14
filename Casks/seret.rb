cask "seret" do
  version "1.0,440"
  sha256 "2f1a1fb1cb90a21aa4efe4a9b449ee39ef33916e353ebb9e4fdbee0bc1f0bad6"

  url "https://ilyabirman.net/seret/download/ilyabirman-seret-#{version.csv.first}.zip"
  name "Seret"
  desc "Video player"
  homepage "https://ilyabirman.net/seret/"

  livecheck do
    url :url
    strategy :extract_plist
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Seret.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Seret.app"]
  end

  zap trash: [
    "~/Library/Preferences/net.ilyabirman.Seret.plist",
    "~/Library/Saved Application State/net.ilyabirman.Seret.savedState",
  ]
end
