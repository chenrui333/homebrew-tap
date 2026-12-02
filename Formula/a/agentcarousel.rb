class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.14.2.tar.gz"
  sha256 "c91aa72fe0d01a340a05bd17b8389b413adc7e4ac5f1440ecbdbb5c039995ccf"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b71989d8b442110258c0e7ff1b45bbe32665faf69adb49bbd6404bc5d9b349bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5da30aa45cbc9f79e04afa0b87a1adb7c66a6b5f8e24317388fc31e9a7720076"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8ae131e27517eaa745eb887d5f2a34ba4af9e32efd56c6e9fa8f400bb2bcbb8b"
    sha256 cellar: :any,                 arm64_linux:   "bbb055e2337af1153b086f0075f91aa7a7bcb54e3f1cc48660c3418afc1089c5"
    sha256 cellar: :any,                 x86_64_linux:  "739cbcd4f08108f3618c8f9a8765f7c74e818e2a2bdc35d849b0861be97934bb"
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
