class Macfan < Formula
  desc "Terminal UI for controlling Mac fan speeds via SMC on Apple Silicon"
  homepage "https://github.com/raminsharifi/MacFanControl"
  url "https://github.com/raminsharifi/MacFanControl/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "4a1b73b4f4fe54835d6038cd7e32a22204ef5426c8872b9af0e608118b9cbdde"
  license "MIT"
  head "https://github.com/raminsharifi/MacFanControl.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "204840b2604ea8b0e3d34a7504147add2b938fa57292cbb96c357a215e25d5a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a46ac87b121ec0475b6a80482482f60ea1f2a0378afa8f63996c979d2ac95116"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cda29e89147d61f856e14f991f6bd24376de089c96c3ed3ef5ba3b5ae6c32377"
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
