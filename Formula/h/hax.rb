class Hax < Formula
  desc "Minimalist, terminal-native coding agent written in C"
  homepage "https://usehax.dev"
  url "https://github.com/OleksandrChekhovskyi/hax/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "3860c851df8ca6bf555c3ab3fb3fdd034e8c26b3ac2d5180142509c50ed173f2"
  license "MIT"
  head "https://github.com/OleksandrChekhovskyi/hax.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7a26b80454dcd77d970d4504d7ffe0c6db27ea5f1d6fee86ab0806d2e82974a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4ae6b45741d8c100b440a66f392cdff85198e366c31fa92ad2a27046fa351de3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "898474e68442e2da089d4fcb3fc793f2336c364943aefe93cd0a72cd9b9309f6"
    sha256 cellar: :any,                 arm64_linux:   "f04091ec387d83bfb122f46bbf9c25d110e41a7a30a2c4929fcae693b9bd713e"
    sha256 cellar: :any,                 x86_64_linux:  "e99c3519401b4229d3689b16bbefd1d97a79626743c53a1d0b75bddeb5f42176"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "jansson"

  uses_from_macos "curl"

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build"
    system "meson", "install", "-C", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hax --version")

    output = shell_output("#{bin}/hax --provider=homebrew-invalid -p hello 2>&1", 1)
    assert_match "unknown provider 'homebrew-invalid'", output
  end
end
