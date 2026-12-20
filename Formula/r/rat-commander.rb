class RatCommander < Formula
  desc "Dual-pane terminal file manager with a built-in viewer and editor"
  homepage "https://github.com/dividebysandwich/rat-commander"
  url "https://github.com/dividebysandwich/rat-commander/archive/refs/tags/v1.10.3.tar.gz"
  sha256 "fd38dcbca09620313779479889acc331dc604227ad9b9a4950079714121dd117"
  license "GPL-2.0-only"
  head "https://github.com/dividebysandwich/rat-commander.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "51963b1d30e10507cb6c5282c9a62f4f707ce61e887cd7c04aaa47cfbb9b412d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6cf889d7c9f48f71ed6f154e85d2fc1d8cf4d57e136034b1885112b817088bef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1b63b4e46a0ed3c2da6b9d0d012d757a049453a408fab153205811198c52b49a"
    sha256 cellar: :any,                 arm64_linux:   "6c8dcc44b9699f508aad14b9b87724f25d890027e12ad83452a3d960ad6f208e"
    sha256 cellar: :any,                 x86_64_linux:  "3399118b69a081a9c9dc24539ea4dc68b10ff47e8bec6e6209f3b42f8611a05f"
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
