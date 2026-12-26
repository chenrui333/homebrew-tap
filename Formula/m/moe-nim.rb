class MoeNim < Formula
  desc "Vim-like terminal text editor written in Nim"
  homepage "https://github.com/fox0430/moe"
  url "https://github.com/fox0430/moe/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "2bb3f24a219b9538647193be063019a9c22038bd483de57333dbb16c83b17b3d"
  license "GPL-3.0-or-later"
  head "https://github.com/fox0430/moe.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb4bb0f072628d3f795392d6494369e10634836b23d137cf71327490f70627aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "115d32c6e9215e2d188408625a1af4eb10849da41ac88b1eb4d09cbf6d1ba7da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "13f1f5a8f90bddcc827bc3ab539fb54b41f082491b1d1c7bd97c9b233727d7d7"
    sha256 cellar: :any,                 arm64_linux:   "067ed037db3cba6feed6f780836c5a40085051414f8f0f5cb63adb32209642d5"
    sha256 cellar: :any,                 x86_64_linux:  "2bdf7f140a118386a767c218f41564fa98e176c2e8923a051b1156ee160020df"
  end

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
