cask "amp-cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.0.1798747244-g2af932"
  sha256 arm:          "0f469de301d96bb0ab8c4745b4a115411d888c21073635f9a211d89b6217b809",
         intel:        "0dd12099b12612188d3af13e8a8e743a8d862e17852f3a1c9c63d07fa5edfd0e",
         arm64_linux:  "8a70760c44481c4e23af1b100b64b1439b72035f5bb3057d53ff1033adb5707e",
         x86_64_linux: "ccd70c85a5ca60f88f1344178637ba0255c2936c235bb5852f5ce95d8bb38c90"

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
