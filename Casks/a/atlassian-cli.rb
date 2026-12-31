cask "atlassian-cli" do
  arch arm: "arm64", intel: "amd64"
  os macos: "darwin", linux: "linux"

  version "1.4.0"
  sha256 arm:          "d8aa25baced92d205a7733dfc2744c44b88800880a4b1dc8b3ca70b7894ef19a",
         intel:        "c0509b223da5ddd8a230f3fc85aa3553a6fda6dd2687bc6d6daa8cf2e9919a3c",
         arm64_linux:  "adc3cc903407845f7ce2ec9dda15dce0b979f646dfd75b3450b5723f7a5adf7c",
         x86_64_linux: "a2129c8712cb26808831614c12b02300bf643a22e3ffb7914f31a9548c19d2b5"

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
