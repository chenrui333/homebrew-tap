class RatCommander < Formula
  desc "Dual-pane terminal file manager with a built-in viewer and editor"
  homepage "https://github.com/dividebysandwich/rat-commander"
  url "https://github.com/dividebysandwich/rat-commander/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "420ef5fdcb8884d262652766282acd597854e50b797bb6d86a9086a46b69aa4b"
  license "GPL-2.0-only"
  head "https://github.com/dividebysandwich/rat-commander.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c6bd019624bd9c8f12393300085a44a6a6af27b2468a9dcf865a35db361b17f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "acae58a01efa6a5b7a5ecaf1cf77177d1dedd472d3af45e9d386b15a9f186212"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "68e4aec5945d92fdef2ff3c72fdd55970bbe74c57a16829f7dd363fa2e230b90"
    sha256 cellar: :any,                 arm64_linux:   "a193d9cf17acb0810c10cfcff8c54d5a9bf2836004aeb648b22360b9163c1ba2"
    sha256 cellar: :any,                 x86_64_linux:  "2149ed289ca4ed6bcf17dc8b8acef9956541cf1aff13c86507946f476bf42c17"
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
