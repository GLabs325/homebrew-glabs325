class LocalepilotCli < Formula
  desc "Check localization files (ARB, JSON, XLIFF, Android, Apple, gettext, YAML)"
  homepage "https://localepilot.app"
  version "1.2.0"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://localepilot.app/updates/download/v1.2.0/localepilot-1.2.0-macos-arm64.tar.gz"
      sha256 "29d440b245e2f891abb529c158b3404944ab7f2f909920b0fb8f8ce094d249ba"
    end
  end
  on_linux do
    on_intel do
      url "https://localepilot.app/updates/download/v1.2.0/localepilot-1.2.0-linux-x64.tar.gz"
      sha256 "eeaf68b156a3dc752b416e7d8a769bebb2172dd5241c6a4ed6c2affa2d5d8d4f"
    end
    on_arm do
      url "https://localepilot.app/updates/download/v1.2.0/localepilot-1.2.0-linux-arm64.tar.gz"
      sha256 "f95f8123a0a812465b6ec74e709589feaa81362d1b83179ebc3cd72d19e8fd09"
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
