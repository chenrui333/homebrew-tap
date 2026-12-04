class Agentcarousel < Formula
  desc "Unit tests for AI agents with LLM judge scoring and signed evidence"
  homepage "https://github.com/agentcarousel/agentcarousel"
  url "https://github.com/agentcarousel/agentcarousel/archive/refs/tags/v0.14.2.tar.gz"
  sha256 "c91aa72fe0d01a340a05bd17b8389b413adc7e4ac5f1440ecbdbb5c039995ccf"
  license "MIT"
  head "https://github.com/agentcarousel/agentcarousel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b0ddcfb524d34dabb5fec1722854f7dd761bd41001649df6ab31da90266867d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b4233c14a6aa82726612c7ae455181a6660e7dda18af1ffbf364871b7873a374"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5bf7aef1bc24706e5b2138ccc2bb61cea9879b14918c25d6acff0ac8d057a428"
    sha256 cellar: :any,                 arm64_linux:   "0838893242e2ccb567accb2da034cfefe5bb475f05673e100afc95f0f9ed5c7c"
    sha256 cellar: :any,                 x86_64_linux:  "06998e73d343f421d9fe06cd508337a653a8c38d900e1ff1d08529774f4bf30b"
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
