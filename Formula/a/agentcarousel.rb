class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "80daec51d754da78b2e9a5ce3c0b26d16dfd9ffcace35afab0500b6c715507e0"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a6d4c4a504c1c7467ee77aa4dee4ac9a99539d82437dcfbc19c0167900829884"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c243d5f24a749e7529e1d62d7a662a679dc77c5d79da12eb662fd9a57bf5f69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "79a0f6e6e3b6ab6af4a6df29ed12935ecbfb4e8cc3b771945a2a636ece0d5f5b"
    sha256 cellar: :any,                 arm64_linux:   "cfe4a9b6ab8b85bad2635e76184fd3c0c7312ba8e20c886879f228c176c5938b"
    sha256 cellar: :any,                 x86_64_linux:  "846460f1106a7e295063006e36477230acf7bc65c0e836cc37010fe957c63d85"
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
