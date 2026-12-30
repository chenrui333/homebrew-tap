cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.19.1"
  sha256 arm:   "f32c36c3058f609bb3a8f02b75c3000ab8affba4590905adc96c9d7ae77f407c",
         intel: "401b7b01913c05b9f0bb3b40383aaab1573b3b4ccdab1decb2146b2c893c33c7"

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
