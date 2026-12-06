class Ccboard < Formula
  desc "Unified Claude Code management dashboard for TUI and web"
  homepage "https://github.com/FlorianBruniaux/ccboard"
  url "https://github.com/FlorianBruniaux/ccboard/archive/cff484cf1701b1eb7970329429d9831d47af3129.tar.gz"
  version "0.25.0"
  sha256 "ffa1198e16559754048aeb5daadbb6c2eb577c7a3eee9da74aa074e98a8b552d"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/FlorianBruniaux/ccboard.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "96de24d4899feb0eb123ec653d32966ee9ad0d1c6486ec95b386e7d9a3f8dca4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f0754d0d2bbdbe70ce536f92701b46266133cbc4a0c40010ae07e6a348595f15"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1525a89bb2eca2a52516b72070683adafb4d707614ae5e1b87c16f8756e00a09"
    sha256 cellar: :any,                 arm64_linux:   "70ceab544ce824375ce78cabf763c1a22cfe1ae8c0e72d51649a241b416c49c3"
    sha256 cellar: :any,                 x86_64_linux:  "42784db72e4261731699b792e6c2f275110e571c7ca7e4498a21e6794449c7bb"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/ccboard")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ccboard --version")

    claude_home = testpath/".claude"
    claude_home.mkpath
    ENV["CCBOARD_CLAUDE_HOME"] = claude_home

    output = shell_output("#{bin}/ccboard stats")
    assert_match "Sessions indexed:", output
  end
end
