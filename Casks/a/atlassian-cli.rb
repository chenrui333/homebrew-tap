cask "atlassian-cli" do
  arch arm: "arm64", intel: "amd64"
  os macos: "darwin", linux: "linux"

  version "1.3.43"
  sha256 arm:          "ec8dfbfccd171ec10a221a7e42f4acb71ba00936378974014114ceb60979f2b8",
         intel:        "e3459fdbc54463e4ec08372e0df2fa69a7030ea0fd0c8fb5a4f55ac5f8a2529e",
         arm64_linux:  "36c88eb5f9d77c657ac6e183e4af67e3de1cfd4e01c12fc69acc212cb5c11e93",
         x86_64_linux: "ed1a482d9ea9b072a035c17c64471e78b6aa679be723ced9317c6d207d70c8d8"

  url "https://acli.atlassian.com/#{os}/#{version}-stable/acli_#{version}-stable_#{os}_#{arch}.tar.gz"
  name "Atlassian CLI"
  desc "Command-line interface for Atlassian Cloud"
  homepage "https://developer.atlassian.com/cloud/acli/guides/introduction/"

  livecheck do
    url "https://acli.atlassian.com/linux/deb/dists/stable/main/binary-amd64/Packages"
    regex(/^Version:\s*v?(\d+(?:\.\d+)+)~stable$/i)
  end

  binary "acli_#{version}-stable_#{os}_#{arch}/acli"

  zap trash: [
    "~/.config/acli",
    "~/.local/share/acli",
  ]
end
