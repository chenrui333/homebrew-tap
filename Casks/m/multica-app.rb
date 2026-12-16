cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.16.1"
  sha256 arm:   "439ff71462f11e6b4a1a3c4d49a30c333cdd448f297625774c4349814ac5e60a",
         intel: "53946bc4edcbfb4e7cf94dbf38db83f6d3ab511e27531fec36c62cf51f2579b9"

  url "https://github.com/multica-ai/multica/releases/download/v#{version}/multica-desktop-#{version}-mac-#{arch}.zip"
  name "Multica"
  desc "Desktop client for the Multica coding agent platform"
  homepage "https://github.com/multica-ai/multica"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "Multica.app"

  uninstall quit: "ai.multica.desktop"
end
