class Codemark < Formula
  desc "Structural code bookmarks"
  homepage "https://github.com/DanielCardonaRojas/codemark"
  url "https://github.com/DanielCardonaRojas/codemark/archive/refs/tags/0.11.0.tar.gz"
  sha256 "ad908fb6aaa21b5852d650d858b1c468e435e9717663d97bb49635098ab5c778"
  license "MIT"
  head "https://github.com/DanielCardonaRojas/codemark.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d5f5b7ac2f2dce548c1a77aece0a2b5a977b157421fddbb1e134f1bc5cebb137"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "44508677c3dc2a2dce69fc328ab79b73c41d7355b440f96554e67bde793091cb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b221710b6536dec4cfee48240c3480f9bbf347faa0ca943e8a42f267bb8a2897"
    sha256 cellar: :any,                 arm64_linux:   "385014fe29aba85b7f73b9d27f821c3e65cdf93e20093629459555ec56b8b0e2"
    sha256 cellar: :any,                 x86_64_linux:  "d03a6a352c566c4c8764380c21ab976b713ca9b6b4b7482f4919d04228ce803b"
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
