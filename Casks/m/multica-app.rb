cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.14.1"
  sha256 arm:   "4d24e81e34a46311af3e9908a8d8b7d2d7b84ad934d8cd00a35c0f7f4d6e5bdc",
         intel: "4908c5d44522f85a638812da855960e04027c937a6bc1b63c5b4fbcf2c57581b"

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
