cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-580"
  sha256 arm:   "04a3bdb2098f231da9f70d0e710e1a2bcf5ee425f7ec833babf5e519da36e68f",
         intel: "71935dcc71cc6e60d1b61c228caf41f7afdf954e425648f35552d0ccf9bdede3"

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
