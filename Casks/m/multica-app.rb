cask "multica-app" do
  arch arm: "arm64", intel: "x64"

  version "0.15.0"
  sha256 arm:   "67473c3b6c9a33fa3b488a0c9a9353154a3765835cf56e402e5e033b16c11b22",
         intel: "e595d3cb4006ccef1b5d09b799a775e13118640f9b917374e1392b4f673a7942"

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
