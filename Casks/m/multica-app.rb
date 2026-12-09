cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.14.3"
  sha256 arm:   "08686c0143a04db8b9cafd585b38e443160143270888f938868905ed2f912e36",
         intel: "6edd11c4d3b49b245b4a9c5d2fa84746229a0a0abd467c71369c7a8d75ca5db9"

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
