class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "7d973c89bebadc0e7def36beef17b37b4d52bc5dd391a19d970a21e359c49feb"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "21feb8f8efd03dfe1a7cefee98e83d3fab8bc8a0779c270a2e9e2859dcdb226c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b98df03ccad34358e677636b10d0585082415dafdd39042790d47b3d3d0995fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "19883cc4788865a20473159a6f8825827f37ef238ec93ee89a4f1cc3986ca257"
    sha256 cellar: :any,                 arm64_linux:   "ddbdb5f305b7173bd98a5389f140da1349e1b52c8f3d6c27cc2d5f1e9d32c939"
    sha256 cellar: :any,                 x86_64_linux:  "44aeaec46cf335351b4352b44fcd6b98b80ce5f87f5d6bda8f3d53ca13c48b59"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    cd "crates/agentcarousel" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/agentcarousel")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agc --version")

    output = shell_output("#{bin}/agc validate 2>&1")
    assert_match(/fixture|found|valid/i, output)
  end
end
