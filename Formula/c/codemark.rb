class Codemark < Formula
  desc "Structural code bookmarks"
  homepage "https://github.com/DanielCardonaRojas/codemark"
  url "https://github.com/DanielCardonaRojas/codemark/archive/refs/tags/0.11.0.tar.gz"
  sha256 "ad908fb6aaa21b5852d650d858b1c468e435e9717663d97bb49635098ab5c778"
  license "MIT"
  head "https://github.com/DanielCardonaRojas/codemark.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dfc8e862b65f4007366dd02c93f549e25f9ae4b9bbae7426ac10b991ad4bfd85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6c21bedf38b0d4853cca20af5ac07be4902410c0b8d855caa782f2309810972d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d33e19d0f891f4ce9846534f0f49ab28a75f84ccfb70aeb1ac935eed3948d6ec"
    sha256 cellar: :any,                 arm64_linux:   "d0c0df8254955ab62af9a977b6deee040430a13d0080536a96fe3b550ff255d3"
    sha256 cellar: :any,                 x86_64_linux:  "8e652dbff8ae9ca8f442b90f498fb41b5eb46c9074fdfa3a803d9a0495d47c48"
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
