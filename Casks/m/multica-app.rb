cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.18.0"
  sha256 arm:   "1777fa9d0fc42396d13bfa8dfd3b88a6d4d3e3acfceb0acb236e6e5af716cb32",
         intel: "3ee49e56808e4ab2c717d228710274f2c5fc83fbed4e3c922c2f5dd52ab34772"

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
