class Satty < Formula
  desc "Modern Screenshot Annotation"
  homepage "https://github.com/Satty-org/Satty"
  url "https://github.com/Satty-org/Satty/archive/refs/tags/v0.23.1.tar.gz"
  sha256 "41c7b3848f7472edb10b1e81209ec2f3cba488698ceefd12e9a89fdb85f984dc"
  license "MPL-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "605e4f6f40c6167efcb64c862ceb5288f82f4768399341f41af1f757539facbc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "20ccf0b8d1f78cb6b246db5bd97b7f9921cb4789170af638c7bb700d5e07c3fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2d959ed55aa6c82d3b9efc19b214727999aadb21591f11c1f38b0f8c582fd47c"
    sha256 cellar: :any,                 arm64_linux:   "03a668a7bb91ccd1ed355a08a113088d72cf398777e3537689c26ff7e3c855dd"
    sha256 cellar: :any,                 x86_64_linux:  "485a0571c46a24e19763dbfb275beedbb819fb41029ccb25190dbf4f175e55af"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gtk4"
  depends_on "libadwaita"
  depends_on "libepoxy"
  depends_on "pango"

  on_macos do
    depends_on "freetype"
    depends_on "gettext"
    depends_on "graphene"
    depends_on "harfbuzz"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    system bin/"satty", "--version"
  end
end
