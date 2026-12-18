class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "14f9b2c15c7e5045c5ce6ee619758af34cd3235ec1f11494ed899f891d2854b6"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "98e1061cf0033c778390535fe9462668a2699301e7f69dca083c4927695c9abe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "319a74a41d17363bd333267df7ca8ab3bbac6625e0b816a23d966186c66f0f1c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9ca50395f15be7b5fe49cb0647a22e7a98e3f0eade9fedcd5c4af15a88392a41"
    sha256 cellar: :any,                 arm64_linux:   "43b6ad6785beba981aa3c5f82da8e8cbd8abf6d000dc80cc0d46728addc88731"
    sha256 cellar: :any,                 x86_64_linux:  "26f4f0610f2820e17908b10a9880d2a375295e04f2855f414f8519dd4220a6f9"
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
