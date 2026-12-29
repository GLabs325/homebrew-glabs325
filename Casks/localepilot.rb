cask "localepilot" do
  version "1.2.1"
  sha256 "ab204c5b48e0d81318df502fb31f47c842ad5db6f1ef814527d23d507cebe5bf"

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
