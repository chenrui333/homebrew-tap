cask "proton-pass-cli" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "2.8.2"
  sha256 arm:          "2b1d382eb991326ade5fe34ce636e3f039332f9f50b0f5c16263633f47bbcdc9",
         intel:        "f269a7097bb7564f7b5fd00871a12a60791fba5af113d8e47c952531b544b5cc",
         arm64_linux:  "ea1b91740b65e153b5bda44b1b30fab7a8a98af8be24c290cb2fcd688918e1b1",
         x86_64_linux: "c23dd5acb5acbc66a6a19741c2e3f36080e949c2e753e23ecf4ced95b8cbe555"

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
