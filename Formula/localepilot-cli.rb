class LocalepilotCli < Formula
  desc "Check localization files (ARB, JSON, XLIFF, Android, Apple, gettext, YAML)"
  homepage "https://localepilot.app"
  version "1.1.0"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://localepilot.app/updates/download/v1.1.0/localepilot-1.1.0-macos-arm64.tar.gz"
      sha256 "258d8358d5fa7d8a6453e04c2a6c467c946782c3ae9d6a9e1b2ff5eeb692bd33"
    end
  end
  on_linux do
    on_intel do
      url "https://localepilot.app/updates/download/v1.1.0/localepilot-1.1.0-linux-x64.tar.gz"
      sha256 "45fae869b6acb3b34048a70602cb3c1c492b78d4c770e597a2a228eacbb47db2"
    end
    on_arm do
      url "https://localepilot.app/updates/download/v1.1.0/localepilot-1.1.0-linux-arm64.tar.gz"
      sha256 "412343f70929e07bb7c7f8d50e1f8034b2d85e6d61d139401f55281f025e98de"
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
