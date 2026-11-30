cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-509"
  sha256 arm:   "91d6fb3c08c2ee4727a16b8f1583111bc6048b60e2573e83d5a1d0c6a080fbba",
         intel: "71b7c512155a3c15ed9583fda21b8a326f9213b9dbf5792997259b9081648848"

  url "https://github.com/anomalyco/opencode-rune/releases/download/v#{version}/OpenCode-Rune-#{version}-macos-#{arch}.dmg"
  name "OpenCode (Rune)"
  desc "Rust-based desktop client for OpenCode"
  homepage "https://github.com/anomalyco/opencode-rune"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+-dev-\d+)$/i)
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "OpenCode (Rune).app"

  uninstall quit: "anomaly.opencode-rune"
end
