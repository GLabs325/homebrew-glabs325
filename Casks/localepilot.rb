cask "localepilot" do
  version "1.1.0"
  sha256 "7ed4bb536b4423c5a7da47dd8914fb976772e50e4b5cfae4859560b62494f228"

  url "https://github.com/ramah/localepilot-releases/releases/download/v#{version}/LocalePilot-#{version}-macos.dmg"
  name "LocalePilot"
  desc "Translates ARB, i18next JSON and String Catalog files, checks placeholders"
  homepage "https://localepilot.app/"

  livecheck do
    url "https://localepilot.app/updates/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :ventura

  app "LocalePilot.app"

  zap trash: "~/Library/Containers/com.glabs325.localepilot"
end
