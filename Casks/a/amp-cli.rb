cask "amp-cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.0.1798416062-g12f8e3"
  sha256 arm:          "1badd79942e3d1e0812af2f6b31e526d5a01a69068a6e667996423f10fec712d",
         intel:        "8823676443d26fa6ba142cd2a67b998de0bd0a2d67c1b818ea8267842a69b5d3",
         arm64_linux:  "d7d55665ab80ffc7243e049c0a753f9307d7fef7dded9050f7b0dab78bfc9a66",
         x86_64_linux: "68f7cc6f66443c00db6e8f7f504ca9f74f7ef11fef76516f697674d285af876f"

  url "https://static.ampcode.com/cli/#{version}/amp-#{os}-#{arch}"
  name "Amp CLI"
  desc "Coding agent for your terminal and editor"
  homepage "https://ampcode.com/"

  # Upstream publishes several builds a day.
  livecheck do
    url "https://static.ampcode.com/cli/cli-version.txt"
    regex(/^v?(\d+(?:\.\d+)+-g\h+)$/i)
    throttle days: 1
  end

  binary "amp-#{os}-#{arch}", target: "amp"

  zap trash: [
    "~/.cache/amp",
    "~/.config/amp",
    "~/.local/share/amp",
  ]
end
