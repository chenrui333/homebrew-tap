cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-513"
  sha256 arm:   "432b201c08c06e0864b36177c80918204e1633daca692e70563a35e6569d82bb",
         intel: "1b6f85bd039956725e5e8147a09427e34ae86728b2fcaa022b8619b292c31879"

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
