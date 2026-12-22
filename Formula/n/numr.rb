class Numr < Formula
  desc "Natural language calculator with a terminal UI and command-line interface"
  homepage "https://github.com/nasedkinpv/numr"
  url "https://github.com/nasedkinpv/numr/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "2899083ba535701a326bb32e577b7806c2376e279556c30cef4f405e4c418db0"
  license "MIT"
  head "https://github.com/nasedkinpv/numr.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a4733593ca78580cacbef8f75f3fa37eebd6d6616901927656fcd589310a3941"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c2239bed3ff7ced7e1f7652e34740f38aab8258c4e62659634fa1034de62977"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6493f42c531f7d2116b321a9859bff6d5ce50cac2795c8d99c9c33247448cb96"
    sha256 cellar: :any,                 arm64_linux:   "348b3e93e1417f82af52b99123c9cf3c9b67d3feb8d14de470f6e999fe298d10"
    sha256 cellar: :any,                 x86_64_linux:  "2843bdbac25ed2867004c38c36dc8564e32bf6ce2666a868b2322f51bb1add57"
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
