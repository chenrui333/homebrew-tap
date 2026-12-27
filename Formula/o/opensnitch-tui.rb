class OpensnitchTui < Formula
  desc "TUI for OpenSnitch"
  homepage "https://github.com/amalbansode/opensnitch-tui"
  url "https://github.com/amalbansode/opensnitch-tui/archive/refs/tags/v0.0.4.tar.gz"
  sha256 "116725830b11e4acf297ed148ecc3bd7733b2368f3d8a2d25c8ab8d0e664599c"
  license "GPL-3.0-only"
  head "https://github.com/amalbansode/opensnitch-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any, arm64_linux:  "94c8c965e24af22fc9f6fd9489500774661dde79d542c48e199116bbefd6ac32"
    sha256 cellar: :any, x86_64_linux: "936a5de80749ab4dbff2af9385bd7d0e554e9cf2a9b8cef504c962f2c8961ace"
  end

  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # opensnitch-tui is a TUI application
    assert_match version.to_s, shell_output("#{bin}/opensnitch-tui --version")
  end
end
