cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.19.0"
  sha256 arm:   "82fda6e6f0d4728b49c858f488b65f1a5b985a02a7013ccb220b7fcff986e116",
         intel: "742a777a711070870542d52c1d0b3b307b3cf3374cdc71e0d5fe77f0d0767956"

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
