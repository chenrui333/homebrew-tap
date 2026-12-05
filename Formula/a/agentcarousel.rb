class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.14.3.tar.gz"
  sha256 "8088d51b51dea1f47f5211b23e5b83db7d2a01c2fd5f2b56221d016db91b9c25"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e8afad5710c95794dc94acffbb4a3756e6579b302f8ea72a479e85bb073a7e3b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e565fec899a8185d837ac0f9a5cace7b13bd2f5999393644161d0e41ea7b34e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4113e8e86930a0c72efba2bc2464ea3e97264021116b0fa7e98b6ca1edcf5e2a"
    sha256 cellar: :any,                 arm64_linux:   "1ffbcf4abdb4fa6584506629a9beddb6ab480d8a211c636ac755328b7af87d7e"
    sha256 cellar: :any,                 x86_64_linux:  "1d60db1c962baab8967b8d631a135b9ced2d1f13c81cddfd0182f74560be31d1"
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
