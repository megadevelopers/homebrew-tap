cask "bell" do
  version "1.0"
  sha256 "3905010d7417f0b254aee72109b610f6a6703f585611dab269a22765090eddd5"

  url "https://ilyabirman.net/bell/download/ilyabirman-bell.zip?v=#{version}"
  name "Bell"
  desc "Menu bar bell that rings at random intervals"
  homepage "https://ilyabirman.net/bell/"

  livecheck do
    url :url
    strategy :extract_plist
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Bell.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Bell.app"]
  end

  zap trash: "~/Library/Preferences/net.ilyabirman.Bell.plist"
end
