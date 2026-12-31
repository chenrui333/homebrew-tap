cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.19.2"
  sha256 arm:   "d599a5ed43531b68dcb743e46902a97c237d3c71689b9eafcd7a0db10ca4d537",
         intel: "e860addb87caa7e8ccc87e0806d5f7f2359ef0c58a070772c113058420fb8272"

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
