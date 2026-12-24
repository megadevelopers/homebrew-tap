cask "seret" do
  version "1.0,462"
  sha256 "23d56d283e468a9a0b4361f50dec160f4a38decc2f51fdf9646322d316225a9a"

  url "https://github.com/megadevelopers/homebrew-tap/releases/download/seret-#{version.tr(",", "-")}/ilyabirman-seret-#{version.csv.first}.zip"
  name "Seret"
  desc "Video player"
  homepage "https://ilyabirman.net/seret/"

  livecheck do
    url :url
    regex(/^seret-(.+)-(.+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag.match(regex)&.captures&.join(",") }
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Seret.app"

  uninstall quit: "net.ilyabirman.Seret"

  zap trash: [
    "~/Library/Preferences/net.ilyabirman.Seret.plist",
    "~/Library/Saved Application State/net.ilyabirman.Seret.savedState",
  ]
end
