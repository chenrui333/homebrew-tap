class Macfan < Formula
  desc "Terminal UI for controlling Mac fan speeds via SMC on Apple Silicon"
  homepage "https://github.com/raminsharifi/MacFanControl"
  url "https://github.com/raminsharifi/MacFanControl/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "4a1b73b4f4fe54835d6038cd7e32a22204ef5426c8872b9af0e608118b9cbdde"
  license "MIT"
  head "https://github.com/raminsharifi/MacFanControl.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d682fc633de95d6c929e36475be79c650c8eb397828e28569d1d1b26195263e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7a98f6a8dd629fa68723cfcffed13fbf723e04e8445010ab77f8893d5445f5d6"
  end

  depends_on "rust" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "open3"

    assert_match version.to_s, shell_output("#{bin}/macfan --version")
    output, status = Open3.capture2e(bin/"macfan", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
