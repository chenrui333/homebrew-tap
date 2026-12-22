class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "74482b8c8c766bb9e0d26f07f3aa4a78b002c9a6f34884256319a1287213cbe9"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c44c2011fea5358520d2e7d83bb4c84c5f3a9f7b05776b3f4ba7bf2c39c73944"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "79860d5e3b32d0ad69fcc34baefc7efbf29ede3f3bdc050c50f22f431102d231"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f6e4c10adffe9102ce3cc088f2ff8fd8172ae3986919cf940ea7a7450c4029cf"
    sha256 cellar: :any,                 arm64_linux:   "2331135a4a0cbbff1688cc4725faefc8643dc992040f7309fd596d2a291298d9"
    sha256 cellar: :any,                 x86_64_linux:  "2b96c9bb7928c849ad73bbbe8ba33ebf286fa69f9fdf0ac2fe45e23b9aefe87d"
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
