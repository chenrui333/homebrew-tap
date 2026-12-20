class RatCommander < Formula
  desc "Dual-pane terminal file manager with a built-in viewer and editor"
  homepage "https://github.com/dividebysandwich/rat-commander"
  url "https://github.com/dividebysandwich/rat-commander/archive/refs/tags/v1.10.3.tar.gz"
  sha256 "fd38dcbca09620313779479889acc331dc604227ad9b9a4950079714121dd117"
  license "GPL-2.0-only"
  head "https://github.com/dividebysandwich/rat-commander.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4207dc1d8b345300a220dceff48bb3e2f5881268153cb50364b2c6c28ed96d6d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68c6390c0cba060af86efc81aa123c16f8698689b743883805357fa1f09bf376"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c3ef22aae13b991fc9549ecb45036419ac9fc427d1a6e3178df2b8a665d63d00"
    sha256 cellar: :any,                 arm64_linux:   "d7c9480d49d18956378604ce96ec7692912c3d3fc4fc75df2ece848cc450bc6f"
    sha256 cellar: :any,                 x86_64_linux:  "b11bdcba1cae438d48508a7bd100094a497c0ad8a55c83dd9fcceb732682143a"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "xz"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    bin.install_symlink "rc" => "rcedit"
    pkgshare.install "packaging/shell/rc.sh", "packaging/shell/rc.fish"
  end

  test do
    # FIXME: Upstream does not expose a version command; add a version assertion when available.
    (testpath/"disk.img").binwrite("rat\x00commander")
    assert_equal "rat\x00commander", shell_output("#{bin}/rc --image-read disk.img")
    assert_match "image-read missing.img:", shell_output("#{bin}/rc --image-read missing.img 2>&1", 1)
  end
end
