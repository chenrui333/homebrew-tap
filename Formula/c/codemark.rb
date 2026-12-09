class Codemark < Formula
  desc "Structural code bookmarks"
  homepage "https://github.com/DanielCardonaRojas/codemark"
  url "https://github.com/DanielCardonaRojas/codemark/archive/refs/tags/0.9.5.tar.gz"
  sha256 "628cabc264a874cdf8b7322a3f8531c68d2d8df315e0487d58c494db3d1ed94d"
  license "MIT"
  head "https://github.com/DanielCardonaRojas/codemark.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f3b7a9a00e66bab7aeac2453a852c89f7db593909375e642014781781c2c19fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "42e17e85e0c4f5cb857f2c028976f80b4eb41707cb511d8f9f3797d3b14a233f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "23c56357b4db14aecd7efbf37eba86bb641dfb78eee4362a646c0b111236166e"
    sha256 cellar: :any,                 arm64_linux:   "07ab9cc9e82384a3c9a1e06d54d3b162872cd7d35283fe96acd8ca44ee033e95"
    sha256 cellar: :any,                 x86_64_linux:  "fc80193958b5ada7594d2978c57b8912d45c90e9dba65afe2f96888e183ce184"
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
