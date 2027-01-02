cask "amp-cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.0.1798833632-g0d2a81"
  sha256 arm:          "7c0d9624b1e5bacec29797b0f55346fafdef8da8f8d07b899825dac438710de7",
         intel:        "6727b441ed998448b55d581e87ba1bc8830cd659dae6bd29619a94661f441d8e",
         arm64_linux:  "93a22e3018502c92b7e3a92e4ca8c0edf239ff3fe851155151812823c7730045",
         x86_64_linux: "9bfb401536356cae73068f098fb5f45c22a7f7bf03c50549d57b982010cf17e8"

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
