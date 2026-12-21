class Ziglint < Formula
  desc "Linter for the Zig programming language"
  homepage "https://github.com/DonIsaac/zlint"
  url "https://github.com/DonIsaac/zlint/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "f26ac7c6fd27ba28d1b21f630653b82ff410b2b5539475c3e45a2cce780d2ab1"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "34773149d55090f8d0930d677ce765524c11360e38483848c18771b72e804588"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "038e2574ed2b8f73f6f984a7838276b57ae93fa8b7d99d1143f5cb9aa54fa03f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c3d1dd643c7df33d197ddf58b28ff74dbbd06de16ce05e1c26a14a881c8ddf84"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "04cc048ca82279632ed78c89ac98607b7bef2d1221b8f80003131c1f2c64f7ba"
  end

  depends_on "zig" => :build

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch"
  end

  def install
    # The default install step also installs test binaries, including one named `test`.
    system "zig", "build", "-Dversion=#{version}", *std_zig_args(prefix: buildpath/"zig-out", release_mode: :fast)
    bin.install "zig-out/bin/zlint"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zlint --version")

    (testpath/"valid.zig").write <<~ZIG
      pub fn main() void {}
    ZIG

    output = shell_output("#{bin}/zlint #{testpath}/valid.zig 2>&1")
    assert_match "Found \e[33m0\e[39m errors and \e[33m0\e[39m warnings", output
  end
end
