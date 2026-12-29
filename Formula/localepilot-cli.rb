class LocalepilotCli < Formula
  desc "Check localization files (ARB, JSON, XLIFF, Android, Apple, gettext, YAML)"
  homepage "https://localepilot.app"
  version "1.2.1"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://localepilot.app/updates/download/v1.2.1/localepilot-1.2.1-macos-arm64.tar.gz"
      sha256 "5b57c46a340fd31a1f7916180a8de1c11c98839765b98e9f3317f8a7617b95f3"
    end
  end
  on_linux do
    on_intel do
      url "https://localepilot.app/updates/download/v1.2.1/localepilot-1.2.1-linux-x64.tar.gz"
      sha256 "ef55deb3a56aa31f697b0d677b0ad8bcd8c1515fdc7559a8a515a3eeab9646db"
    end
    on_arm do
      url "https://localepilot.app/updates/download/v1.2.1/localepilot-1.2.1-linux-arm64.tar.gz"
      sha256 "0aff2b7447a9436db1f9af197fcbbddc8e661de685c25e076a39351ccb5f0ae9"
    end
  end

  def install
    bin.install "localepilot"
    prefix.install "EULA.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/localepilot --version")
    (testpath/"l10n").mkpath
    (testpath/"l10n/app_en.arb").write('{"hello": "Hello {name}!"}')
    (testpath/"l10n/app_fr.arb").write('{"hello": "Bonjour {nom} !"}')
    shell_output("#{bin}/localepilot check #{testpath}/l10n --source en --quiet", 1)
  end
end
