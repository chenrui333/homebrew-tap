cask "amp-cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.0.1798344042-g4c85a9"
  sha256 arm:          "231f644e367d994cabd4faaa887b66077109893d7525ca32c2f63c7dc0ec234a",
         intel:        "c1e8a50228ec5ac17ece0d5ec1447da8d2dc813fb77251d76e0c5c834f6885e0",
         arm64_linux:  "4e1cdc4a3e56027957b3435cb89962008a62487293889e04ec3c12832ef530b8",
         x86_64_linux: "2fca44283a528287321344f7102de421a59820e3a203f7e6c5f70a5cde9976ae"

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
