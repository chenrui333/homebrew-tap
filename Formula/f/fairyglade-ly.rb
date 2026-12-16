class FairygladeLy < Formula
  desc "TUI (ncurses-like) display manager for Linux and BSD"
  homepage "https://codeberg.org/fairyglade/ly"
  url "https://github.com/fairyglade/ly/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "1cf5d011e2a97bd1d342cbacbe4e510a3d2adb1ee22b777d57fb194b9b1e4621"
  license "WTFPL"
  head "https://codeberg.org/fairyglade/ly.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7a20755b5b1da33439b5b9f603dcaa321f6cea7b49289e94c475619a275cbc48"
    sha256 cellar: :any, arm64_linux:  "4a29694ed595ee2ef7dc15d3acee4ab4407bd64ab2ddad93c1c882308d308c8a"
    sha256 cellar: :any, x86_64_linux: "f4db430c7cdc411ab3e56d782a52d6d04e29d2c1cc33959a2d53140fb80dffbd"
  end

  depends_on "pkgconf" => :build
  depends_on "zig" => :build
  depends_on "libxcb"
  depends_on :linux
  depends_on "linux-pam"

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch=all"
  end

  def install
    # The C translator does not inherit the executable's Homebrew search prefixes.
    inreplace "ly-core/build.zig", "mod.addImport(name, pam.mod);", <<~ZIG
      pam.addSystemIncludePath(.{ .cwd_relative = "#{formula_opt_prefix("linux-pam")}/include" });
      pam.addSystemIncludePath(.{ .cwd_relative = "#{formula_opt_prefix("libxcb")}/include" });
      mod.addImport(name, pam.mod);
    ZIG

    args = %W[
      --search-prefix #{formula_opt_prefix("libxcb")}
      --search-prefix #{formula_opt_prefix("linux-pam")}
    ]

    system "zig", "build", *std_zig_args, *args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ly --version 2>&1")
    (testpath/"config.ini").write "animation = none\n"
    output = shell_output("#{bin}/ly --validate-config #{testpath}/config.ini 2>&1")
    assert_match "no errors detected!", output
  end
end
