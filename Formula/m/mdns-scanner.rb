class MdnsScanner < Formula
  desc "Scan networks for IPs and hostnames, including mDNS aliases"
  homepage "https://github.com/CramBK/mdns-scanner"
  url "https://github.com/CramBK/mdns-scanner/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "6d85f2f69908a546b2a21983da5c6a0b4a99de95acb79877c391ca041c1d521e"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/CramBK/mdns-scanner.git", branch: "trunk"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e0f0d05e363222daa1f1f59b62e9471d37ddf6fc139675aedc5c816edaa31521"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "30466542fc1edb9cd4dc4355d55c1441821ad3a183908e0bf29a7ed76fbad282"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "22a3ebabef6578648c9c3c5b6a91334a5a8efc7879a2bf54b385d5930e12650a"
    sha256 cellar: :any,                 arm64_linux:   "52d1f6190bdd4e8ddb6154481c88a5a99e40d2ebf2aead9e25f639bde1c9a6a8"
    sha256 cellar: :any,                 x86_64_linux:  "4c685f63b25b6d62dfa8de15035dfb04d6dce29fec57fef92c7c7d48495598ca"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdns-scanner --version")
    assert_match "# mdns-scanner configuration file", shell_output("#{bin}/mdns-scanner dump-default-config")
  end
end
