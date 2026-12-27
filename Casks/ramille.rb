cask "ramille" do
  # "version,build": the release tag is v<version>-b<build> (for example v1.0.0-b1000099).
  version "1.2.0,1020099"
  sha256 "e47ff2252c076f12cd27591e7b38197c1e922e48c3e26ed969f49be9e6446186"

  url "https://ramille.app/updates/download/v#{version.csv.first}-b#{version.csv.second}/Ramille-#{version.csv.first}.dmg"
  name "Ramille"
  desc "Git client that shows what you are about to push and the conflicts to expect"
  homepage "https://ramille.app/"

  livecheck do
    url "https://ramille.app/updates/appcast.xml"
    strategy :sparkle do |item|
      "#{item.short_version},#{item.version}"
    end
  end

  auto_updates true
  depends_on macos: :monterey

  app "Ramille.app"

  zap trash: [
    "~/Library/Application Support/com.glabs325.jalon",
    "~/Library/Preferences/com.glabs325.jalon.plist",
  ]
end
