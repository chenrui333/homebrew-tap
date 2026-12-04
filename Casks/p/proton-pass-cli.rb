cask "proton-pass-cli" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "2.8.1"
  sha256 arm:          "dd601161729ab9df322168da17da8e17d348a5cd8d4d681d938fe36a4dff938b",
         intel:        "c5961c822ea34aecc1d4a2443a3f905d4b7197a7196f4df00b75b24605b4b5ee",
         arm64_linux:  "b60f6c9dc65fe4a2ce3fab3b0cddf1832d902e3422d554f55549df4e1fe88a56",
         x86_64_linux: "d7589cee24326cb8cf839636e979afcfcbbe6518ac6c8d5d903ec613104b1bfe"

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
