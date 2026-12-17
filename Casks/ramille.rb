cask "ramille" do
  # "version,build": the release tag is v<version>-b<build> (for example v1.0.0-b1000099).
  version "1.1.0,1010099"
  sha256 "27d042c717a60378b537e145f35caf01d84161aee22b68e315b5a466691e0ffd"

  url "https://github.com/ramah/ramille-releases/releases/download/v#{version.csv.first}-b#{version.csv.second}/Ramille-#{version.csv.first}.dmg"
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
