class RatCommander < Formula
  desc "Dual-pane terminal file manager with a built-in viewer and editor"
  homepage "https://github.com/dividebysandwich/rat-commander"
  url "https://github.com/dividebysandwich/rat-commander/archive/refs/tags/v1.10.1.tar.gz"
  sha256 "2f836f8fdea84d3268eb5db0b6e99363d12ae4fbd091486900392fd8221f99f9"
  license "GPL-2.0-only"
  head "https://github.com/dividebysandwich/rat-commander.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8e3b39f7a408e340cfc0a1de9924525511ab5ffd34397a6d80bdefd4414a86c9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ca521963878c660355d5045d95cd13a5529ec62432ef1374dd8780415e4fc000"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3d554c33fc030e5fc1729a9f5986e0224ddc6f89e232aad60cf449bfab921e73"
    sha256 cellar: :any,                 arm64_linux:   "5b9caa5534d9628b910ba7f04515d2cca50b90790fe2b18bc651e7b1d48c76b0"
    sha256 cellar: :any,                 x86_64_linux:  "40282c78245693fb4801b5b1c2e7f346cf39fe9bb14b39632833ca208bd6c9a4"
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
