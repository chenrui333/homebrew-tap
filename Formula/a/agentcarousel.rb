class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "243af5ca7498f5b6017307388078fc7f5929d89e204c45cb25b908c3c8a08ff7"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "eaea96c599f11366b53f544300e20214a5b51f29f0ae5b4660249da215d339b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e36134248b5d1d2c6910fe517b732132eca22a7b229dd5a12dfaa2be38954bcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3595d43ac22a2897109eb9cb8fd58156c7f54a8a6563096a63e27df9427d5080"
    sha256 cellar: :any,                 arm64_linux:   "222b90ba295600d0c8c74b74a9087a55097295b504c894d757e64d27ed67c125"
    sha256 cellar: :any,                 x86_64_linux:  "67d10d6ad7730531e8dd1311daec7cfab11cecc8d2a09a40bc180b2c26be332f"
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
