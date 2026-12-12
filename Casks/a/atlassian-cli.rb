cask "atlassian-cli" do
  arch arm: "arm64", intel: "amd64"
  os macos: "darwin", linux: "linux"

  version "1.3.42"
  sha256 arm:          "af986b4ebcd9bcc3c60515b60b3057f7ae11e9139dee72502d46192c6a5aff9e",
         intel:        "6dd83aa7e40ce2a9b192f476840ac93866e5cf5a60fd463afcc7f7487d409630",
         arm64_linux:  "5342418e889b5f90f7d6f7c66ecb8049f3d2429eaddbf0913cb78682139010b7",
         x86_64_linux: "140d0a3a688cec7e1aa209a3592b129669ce983109da063c3539b4a930021967"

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
