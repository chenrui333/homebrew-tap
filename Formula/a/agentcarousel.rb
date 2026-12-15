class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "cf86021aab562aeb28c3713918ff0cb03f5bf4d481a7fabd4b3b2d2b5dead9a0"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "08fe312e00ebffc61b1858f50ea773e40f4c35441e3cd0c13a2697e6db7de3eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "02488c6893dcfa5b43f9b7aa06dfcc783e566325e970466f8a1ae4f5fe22f213"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d3bca59cd3cdb647cc921c70e279ba485c82ea753ed98f6d2f4e27160f7be960"
    sha256 cellar: :any,                 arm64_linux:   "358e71ceb8f28120529eac3573a7a99c52a46b89f590fba1162af60553bf407d"
    sha256 cellar: :any,                 x86_64_linux:  "6904ebe91e44b57b2f04cca5083a60bf00adb7703c7a519c0332a881fa9675f0"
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
