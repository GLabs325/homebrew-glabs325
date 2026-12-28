cask "localepilot" do
  version "1.2.0"
  sha256 "da2cdc5eb055629ac46c35552f38d558299010c60b90e31396d5926f9b897fd9"

  url "https://localepilot.app/updates/download/v#{version}/LocalePilot-#{version}-macos.dmg"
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
