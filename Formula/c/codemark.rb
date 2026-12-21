class Codemark < Formula
  desc "Structural code bookmarks"
  homepage "https://github.com/DanielCardonaRojas/codemark"
  url "https://github.com/DanielCardonaRojas/codemark/archive/refs/tags/0.10.0.tar.gz"
  sha256 "fcb0621b8a8e68710194dcb1285abefc75b0e18a09549153ff84a884967382d7"
  license "MIT"
  head "https://github.com/DanielCardonaRojas/codemark.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7dbf06b5393795697d5a3af51ea173064a78f3f8aa7c3cba3a1ea1b536d97305"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "344dce6cd69868d1be38991afafd47850d2b267e9c7454f22f0e76813d1b692a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "60dde4b5e20d8650aa77aa218b9b9c133af1a8ddfa98b55c0d447874c575e830"
    sha256 cellar: :any,                 arm64_linux:   "1ca840eec181283ce6e9fb4111f0efd9bec265ddaa6fe68a884be8b6068ca42e"
    sha256 cellar: :any,                 x86_64_linux:  "7a38c7858abb963015907949b869cf7d1447641a2c7ab6f293d3c7f2f8a96325"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/codemark-cli")
    generate_completions_from_executable(bin/"codemark", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/codemark --version")
    # Other grammars are installed dynamically; Dart remains bundled.
    assert_match "dart", shell_output("#{bin}/codemark languages list").downcase
  end
end
