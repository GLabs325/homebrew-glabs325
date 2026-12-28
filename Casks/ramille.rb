cask "ramille" do
  # "version,build": the release tag is v<version>-b<build> (for example v1.0.0-b1000099).
  version "1.2.1,1020199"
  sha256 "70b0be2ec4fd081592593a587f6842ec4471956a105eaf1e50d3ac2f77a7cdba"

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
