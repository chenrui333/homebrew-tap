cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.16.0"
  sha256 arm:   "0d65a02f9f1ed0e501d5eb3b29a2bbcb58e5110da87087483e41e6626ce3d21d",
         intel: "d1188e6bbe415092188d454f9a569b464f263ab84dc9074f390e77f95b98a626"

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
