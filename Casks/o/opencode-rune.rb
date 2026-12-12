cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-590"
  sha256 arm:   "b5ad7cbf4449febbb99d73e737e313b363014300e45703aba2ae6a1a4c968797",
         intel: "d15646867aa1af24966adf8e4a9b531210cb4f8c75c2467ca83370f0701871c5"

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
