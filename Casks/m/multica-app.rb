cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.14.2"
  sha256 arm:   "c8e82abaf3dd5da27e017a6fa989793e88bbf34e2897ccf450d0e167f9e038d9",
         intel: "2eb6d3461e2bc4d21a8522061efb5e7a5c29aac25170b2c11f9d7bf17439dc57"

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
