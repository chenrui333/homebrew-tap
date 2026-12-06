class Reeve < Formula
  desc "Local web development stack manager"
  homepage "https://github.com/yetidevworks/reeve"
  url "https://github.com/yetidevworks/reeve/archive/refs/tags/v1.1.6.tar.gz"
  sha256 "5195d6817ac795ae7189632804ed0b29a2e609bc8b7564c83cdccda38ae569f0"
  license "MIT"
  head "https://github.com/yetidevworks/reeve.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "969fedd8d407291075556c7c0c77c61e2ecf452a3a4924544ce4654e9e747a7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "aa1e4628e64249fa6048ccc41ec8f1039cf480d1eadb67aa24e55c0341dc00bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "50445b2fbe007a81882f58177e0c4f5e2915478331c1aef0740b04a60e0d57e2"
    sha256 cellar: :any,                 arm64_linux:   "1bf2e313a8248f92890bfdbfb3875826d3c350c294834c9c4a2dac851015031e"
    sha256 cellar: :any,                 x86_64_linux:  "e9210440df0328eb43e903eacb7817e1e2bcfaa627374a23605e44c93670c3dc"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/reeve")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/reeve --version")
    assert_match "No PHP versions installed", shell_output("#{bin}/reeve php list")
  end
end
