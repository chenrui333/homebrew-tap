class Reeve < Formula
  desc "Local web development stack manager"
  homepage "https://github.com/yetidevworks/reeve"
  url "https://github.com/yetidevworks/reeve/archive/refs/tags/v1.1.6.tar.gz"
  sha256 "5195d6817ac795ae7189632804ed0b29a2e609bc8b7564c83cdccda38ae569f0"
  license "MIT"
  head "https://github.com/yetidevworks/reeve.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "12b8212903dee07b4b966f5c80a1ad14862891db217d0e2a4660ad1cdd4a81d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c504b645f0a9263409b04ffc0ed8a85f895f050b50eceb37ab1d198b396fd827"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fc1bdda5851a969211b61ee916ac653a04f866a0880668ef6e8e0a32afc10e2c"
    sha256 cellar: :any,                 arm64_linux:   "3b924bfbfbf04dd1f1d798bd82aad203e6f09fa5aba4f08dc1776038874dced7"
    sha256 cellar: :any,                 x86_64_linux:  "a3e96b152eec6809aa1fb434557bc39a2b895d4803c945bc40333b4ac341831b"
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
