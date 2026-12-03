cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.14.0"
  sha256 arm:   "281dd8d1871a11676274f6dd53b33f0a2667ce0a9b675b2a5580a8d917d13b31",
         intel: "5fcffabb2e91eeb368e81fe8f75a6548fb4fcc2e98052af55f2f7a5c1884d821"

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
