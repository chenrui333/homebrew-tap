class Numr < Formula
  desc "Natural language calculator with a terminal UI and command-line interface"
  homepage "https://github.com/nasedkinpv/numr"
  url "https://github.com/nasedkinpv/numr/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "2995c20cb4bf41ceddae5c3f79bc071e1f326e8feeb04091746c19679b9a1745"
  license "MIT"
  head "https://github.com/nasedkinpv/numr.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f814740dc3642fb3525094b11cdf4d10f62bbb7de537a73651ff05c1e7ea0c6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4e70fd1f04bbc9a98278bf621112ef7d0310e7f3a0c9c4067a31adfa226fcde4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b81b3a90530e48dd148257ed1f45a65d333161b2f533d7c53d4eeea027e7f8a3"
    sha256 cellar: :any,                 arm64_linux:   "26a7c929fc6c95c31a8ec60b45b71a2a70da356298dd430178ff3f441a3c9c9b"
    sha256 cellar: :any,                 x86_64_linux:  "8b705565f23a008a23d50f25007b61d42541f32a9b102a5139d2a28af9d75b6b"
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
