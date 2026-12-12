cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-600"
  sha256 arm:   "0ba1606b8f66d65f69d4aa02634ed074f3d14ec79a55e618df94b6c432c5f23a",
         intel: "cef39ac2b028d7984337adf753e83d48cab81a5b361d1bfdcb2c198d20fa8fa7"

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
