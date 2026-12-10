cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-570"
  sha256 arm:   "4206069ac1f046ff2f828ae564d205cf965c37eade618da03e77c0680e53995e",
         intel: "8841c76ea43d5277055c66f85ab237c453e7c42d241083482a9ca991171b3b3e"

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
