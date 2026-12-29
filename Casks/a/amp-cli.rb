cask "amp-cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.0.1798545646-g5306ec"
  sha256 arm:          "55373a0cbce5a360ec850a90f43b3b3606edc1d30ce1ed68eaf296818d25ded1",
         intel:        "a6abe48316f187410e26d3fce49125870a89e426af9e1dfe8a3fc230e107306e",
         arm64_linux:  "c29a05ecff7c73079c81b498f8e0021fed69f01026e96ae5353f55e514791c29",
         x86_64_linux: "d301cdf31e2dc144f8c1282c26730d1ef35dcd80c771f467e0f1b0dd2f14ddd3"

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
