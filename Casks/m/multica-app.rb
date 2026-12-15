cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.15.1"
  sha256 arm:   "2381f593532138cc21c06d4f0fef588099badf96412e587b6d8d4beb5034b565",
         intel: "a5c32353c85842fb63f6451a49acf0de3c34628faf65b47f890bda8d3c79c4c0"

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
