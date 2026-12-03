cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-520"
  sha256 arm:   "15def5ec5a24728223c4e75ede78348d352e8c90a52c64267ec6c329bbe3a86c",
         intel: "8cd18a6fbbb71640d61f93a13a11c510e252f934f9e989cafd5278c92fc3acb8"

  url "https://github.com/anomalyco/opencode-rune/releases/download/v#{version}/OpenCode-Rune-#{version}-macos-#{arch}.dmg"
  name "OpenCode (Rune)"
  desc "Rust-based desktop client for OpenCode"
  homepage "https://github.com/anomalyco/opencode-rune"

  # Upstream publishes several dev builds per day; follow every build number ending in 0.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+-dev-\d*0)$/i)
    strategy :github_releases
  end

  auto_updates true
  depends_on macos: :ventura

  app "OpenCode (Rune).app"

  uninstall quit: "anomaly.opencode-rune"
end
