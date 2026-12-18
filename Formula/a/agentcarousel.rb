class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "14f9b2c15c7e5045c5ce6ee619758af34cd3235ec1f11494ed899f891d2854b6"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3277b5a55ac7eb498398e7c1204a5533e5bdb960de456530c15e0c1703931b50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f5c201fe2e1eb4b2b5200fb9b79342f7f5aea7d8ea130b4655bc747a1260bda8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "35eaad557c736a11581d7d4e37ce0330c8c3373f80feab3895da78cbd2e3e186"
    sha256 cellar: :any,                 arm64_linux:   "6dae87a186e9f2c6fa8b4582568b1d3d3bc6583129a3d214fbf7e6500ee5dd43"
    sha256 cellar: :any,                 x86_64_linux:  "4f44664a185b5acb6e837c32ecc4fbe6c79c723aa8e59e369bcb52550b9fc285"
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
