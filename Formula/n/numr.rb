class Numr < Formula
  desc "Natural language calculator with a terminal UI and command-line interface"
  homepage "https://github.com/nasedkinpv/numr"
  url "https://github.com/nasedkinpv/numr/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "9f1f4efd6f3a63f6ac7e56cd5d5a564a904ff6d37989af3140f7ef981a6df985"
  license "MIT"
  head "https://github.com/nasedkinpv/numr.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a5289cdb62b67f1d768fea89860cecfcb18791fbf32e837e24d40401014ca678"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a6753f10bc48d4f0dc322f346c35926565885c851b98071a1eb81cca09ac8e31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a825447e39107b3d9c5076f76f828ac5d00f15eb26435cf052d56d0b30f88119"
    sha256 cellar: :any,                 arm64_linux:   "00b470f1e372cf6261c372849d93d75a2e8b041a13422f7e6bc13eff9ba5984b"
    sha256 cellar: :any,                 x86_64_linux:  "09ee373e4adfb20bb3848321792018ad78bab5058e492ca142a90454afa9c1fb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/numr-tui")
    system "cargo", "install", *std_cargo_args(path: "crates/numr-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/numr --version")
    # Server mode evaluates with deterministic defaults and skips exchange-rate fetching.
    request = { jsonrpc: "2.0", method: "eval", params: { expr: "20% of 150" }, id: 1 }
    response = JSON.parse(pipe_output("#{bin}/numr-cli --server", "#{request.to_json}\n", 0))
    assert_equal "30", response.fetch("result").fetch("value")
    assert_equal 1, response.fetch("id")
  end
end
