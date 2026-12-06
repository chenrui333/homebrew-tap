class Ohy < Formula
  desc "Lightweight, Privacy-First CLI for Packaging Web into Desktop Apps"
  homepage "https://github.com/ohyfun/ohy"
  url "https://github.com/ohyfun/ohy/archive/b5676863b12308bb68332b7847764f69a9eb60bb.tar.gz"
  version "0.0.0"
  sha256 "2a4d81d68f429cb30b070ed03f1cf02c38b2da4317d5fe91e29be37decc51734"
  license "MIT"
  revision 1

  livecheck do
    skip "no tagged releases"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fcf680bedde6a55822325f983f308b7c58f2b45d1e87124f35fdd248a2079b14"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "728baa71bf46d8145247d85c0573ad0dbacc9e895d4db635e2feb3a331411c27"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "658a0803330a4afecb6310b316d209b6093749880b513b8ab330b6291a95ee1b"
    sha256 cellar: :any,                 arm64_linux:   "7428b7c3f3cc3627bd578194d92c40bf2091740fb68a9539721a26affe1527b0"
    sha256 cellar: :any,                 x86_64_linux:  "a675bdcbed3033b3c34c64ff7c494d18b97400f9996678bd98ee05928ca23fb3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "cairo"
    depends_on "gdk-pixbuf"
    depends_on "glib"
    depends_on "gtk+3"
    depends_on "libsoup"
    depends_on "openssl@4"
    depends_on "webkitgtk"
  end

  deny_network_access!

  def fetch
    # Upstream never commits Cargo.lock; resolve once during fetch so the build stays offline.
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"ohy", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
