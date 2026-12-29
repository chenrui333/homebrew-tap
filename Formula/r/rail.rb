class Rail < Formula
  desc "Terminal mail client for Gmail and Microsoft 365"
  homepage "https://github.com/vitosans/rail"
  url "https://github.com/vitosans/rail/archive/refs/tags/v0.14.3.tar.gz"
  sha256 "b95eeff1fd057a05b5e1ea47602c7674f0bb4ab05f887dafd374c9f8cdfcdf37"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vitosans/rail.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6ae2150e1138583e4be9e1a01ee67385989b83ce2a32b5a5e1923e8b6e09d00a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7c1712f22996810f5e0397d5943e722983d8c07f8468048e97ce3263065c6343"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e3671f1a3c5e1ffb238cb924e770dd0335b5fc0d21153bee16b3855cecf1d211"
    sha256 cellar: :any,                 arm64_linux:   "e75b27be369e97e05df3e87df4e0dfbc622a79680c138b5a5bea2d7ee55213a3"
    sha256 cellar: :any,                 x86_64_linux:  "e2817c2b4ec02b7df69d76ac430153aee46605f5a3249c0e6dfa7a78b817a057"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/rail")
  end

  service do
    run [opt_bin/"rail", "daemon", "run"]
    keep_alive successful_exit: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rail --version")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"brew","version":"1.0"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
    JSON
    assert_match(/"serverInfo":\{"name":"rail","version":"#{Regexp.escape(version.to_s)}"/,
                 pipe_output("#{bin}/rail mcp", json, 0))
  end
end
