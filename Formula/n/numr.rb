class Numr < Formula
  desc "Natural language calculator with a terminal UI and command-line interface"
  homepage "https://github.com/nasedkinpv/numr"
  url "https://github.com/nasedkinpv/numr/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "2995c20cb4bf41ceddae5c3f79bc071e1f326e8feeb04091746c19679b9a1745"
  license "MIT"
  head "https://github.com/nasedkinpv/numr.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3a9470c1e6da19227d30241640901ca64e93f085188078e9057574741e7086c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "29b275c586eb18f07700a6e11c7cd4535015717226ca6d7e5679571f2bf50b7b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "83577ec3f798e54ef29a1e4e48e126f7e00d75064aec56200cab9453772cd290"
    sha256 cellar: :any,                 arm64_linux:   "4db2f981696e6173cbe06996df4ae94058c4bd0969b70f06b26ad74de87959e2"
    sha256 cellar: :any,                 x86_64_linux:  "06f9f59f01f7a3f059c48c28bd7d1fb69c5c961d8bc25a2903dc374ca9124c0b"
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
