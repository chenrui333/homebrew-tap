cask "opencode-rune" do
  arch arm: "arm64", intel: "x64"

  version "0.0.0-dev-560"
  sha256 arm:   "17474a47c57d958f647c3ea8a276a7d9f999688d1f7ebb5926999021f8080102",
         intel: "1916e97d015a3fb34d281c50f4f0454f73563e94d3a46f292193e7cc2850cda3"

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
