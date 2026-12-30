cask "amp-cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.0.1798646444-g22e454"
  sha256 arm:          "7ca1089cc4902ce8627b6ed54328422983a473524164dd85baf937e0d5237f78",
         intel:        "b0c2ceceec857f454585b3de7e8395d8a1bb75f896f7110309f221d7211dd002",
         arm64_linux:  "a14df4a5532604b965cb43dc9a5acc2f6c99919ee27bc2078a74fdbf37b516f1",
         x86_64_linux: "16625b02d7451025c27436da553876a4d9e0e73ded0b836340918e3618a46d6f"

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
