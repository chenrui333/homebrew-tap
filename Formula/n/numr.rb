class Numr < Formula
  desc "Natural language calculator with a terminal UI and command-line interface"
  homepage "https://github.com/nasedkinpv/numr"
  url "https://github.com/nasedkinpv/numr/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "4e60195322abdcb7a1979b94af99f8a6a138aacbb56c9297bd76ff6b32d1ba40"
  license "MIT"
  head "https://github.com/nasedkinpv/numr.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1e2a855008e8a70910af15fc19bc96f488cf3fe3ad663d54e59f04a72978ed7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "319e801579c0c601b60d3dd15bcf7e299ee8f0226694993ad2de0905014c73fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ab09340e5183c31e6c727f5903aa3a38b783ea236bdd3a5e19ebb45e9125903c"
    sha256 cellar: :any,                 arm64_linux:   "1748db796ef30af0866621fce2749ce0ffc7713598343297f4dcc25c15b606d0"
    sha256 cellar: :any,                 x86_64_linux:  "641d60372c589d5c71840acd36bbee915b3b473a718f00de447e305226d64b9c"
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
