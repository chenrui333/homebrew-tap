class Ziglint < Formula
  desc "Linter for the Zig programming language"
  homepage "https://github.com/DonIsaac/zlint"
  url "https://github.com/DonIsaac/zlint/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "f26ac7c6fd27ba28d1b21f630653b82ff410b2b5539475c3e45a2cce780d2ab1"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4d00234c3fc08517c3e0690917630350b50c385b148c582a40b7039aadaf0f36"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a22390b445657f3d434013119d1534565d5b3dad8ee125c1442e338db234e3b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f6185ef2037bf158f60bbaf1e26bfde9a5858013185f74d6bbe0d786eb81da34"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "55224b31e99a0284655f8af28061717f7d501da32e5a93cb7f4c4c6e7381d5e3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2757eefe43052854798a9685eb5fe0cc06cd59a4efae0f28eda3f972e7411337"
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
