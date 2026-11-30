cask "proton-pass-cli" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "2.8.0"
  sha256 arm:          "f3eb26e5c9d76a737dc239921378f2f6220c82c2950589aedee79653d6b6d5b8",
         intel:        "fa1b772a7368ace9299681dc1f58117c7396f2a3868add59dace77089ad72dc2",
         arm64_linux:  "f58e879d9c5d8dae2357958e8184c2b3c462b8cdae3828a44c30294947d169ca",
         x86_64_linux: "8219088a3cb3ec75f2e3001aff18b92939b0f5f957603109c65c09910f4cd0a6"

  url "https://proton.me/download/pass-cli/#{version}/pass-cli-#{os}-#{arch}"
  name "Proton Pass CLI"
  desc "Command-line interface for Proton Pass"
  homepage "https://protonpass.github.io/pass-cli/"

  livecheck do
    url "https://proton.me/download/pass-cli/versions.json"
    strategy :json do |json|
      json["passCliVersions"]["version"]
    end
  end

  binary "pass-cli-#{os}-#{arch}", target: "pass-cli"

  zap trash: [
    "~/.local/share/proton-pass-cli",
    "~/.ssh/proton-pass-agent.*",
    "~/Library/Application Support/proton-pass-cli",
  ]
end
