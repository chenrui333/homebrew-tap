cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-610"
  sha256 arm:   "a69de8d1a7b85dec783b0d2af37956e4780d3094b09bbee4cde51193c28291de",
         intel: "1733461c97fdeb68992e0845ca3dc61328b850924bc90c8e5935b57ad44281db"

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
