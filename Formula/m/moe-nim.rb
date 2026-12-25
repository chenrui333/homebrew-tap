class MoeNim < Formula
  desc "Vim-like terminal text editor written in Nim"
  homepage "https://github.com/fox0430/moe"
  url "https://github.com/fox0430/moe/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "2bb3f24a219b9538647193be063019a9c22038bd483de57333dbb16c83b17b3d"
  license "GPL-3.0-or-later"
  head "https://github.com/fox0430/moe.git", branch: "develop"

  depends_on "nim" => :build
  depends_on "ncurses" # needs 6.1 or newer, and macOS has 6.0

  conflicts_with "moe", because: "both install `moe` binaries"

  deny_network_access!

  def fetch
    system "nimble", "install", "--depsOnly", "-y"
  end

  def install
    # ncurses is loaded with `dlopen`, so the binary needs a run path to find it.
    system "nimble", "build", "-y", "-d:release", "--verbose",
           "--passL:-Wl,-rpath,#{formula_opt_lib("ncurses")}"
    bin.install "moe"
    pkgshare.install "example"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/moe --version")

    assert_match "default configuration file has been created", shell_output("#{bin}/moe --init")
    assert_match "[Standard]", (testpath/".config/moe/moerc.toml").read
  end
end
