cask "seret" do
  version "1.0,462"
  sha256 "23d56d283e468a9a0b4361f50dec160f4a38decc2f51fdf9646322d316225a9a"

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
