cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-550"
  sha256 arm:   "5103068ae0efa9b8df007b8f30044532828aa3ccc133a508701bd3e653a318be",
         intel: "289ef97cd4af919a71349246ce2a59e9bc4fede9dea44db3486b5cf2bc709f1e"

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
