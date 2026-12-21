class Codemark < Formula
  desc "Structural code bookmarks"
  homepage "https://github.com/DanielCardonaRojas/codemark"
  url "https://github.com/DanielCardonaRojas/codemark/archive/refs/tags/0.10.0.tar.gz"
  sha256 "fcb0621b8a8e68710194dcb1285abefc75b0e18a09549153ff84a884967382d7"
  license "MIT"
  head "https://github.com/DanielCardonaRojas/codemark.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d08b18e01b44cb3d89d1ef865ffe7e7333b0a9051dd6d906c8c1266677b09bd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1746c34362e690334f3abd9b481326a63a1bf3ef9c1744cd1b9e317985658b88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "37a3b0d9c3af0f14cb629396561a5b042ca75e5782eef929b061ef5cee697f74"
    sha256 cellar: :any,                 arm64_linux:   "406c6eb2abf4dd99329f4aeb331384c85e6deb8e6cc05246ee9f455f4a10d965"
    sha256 cellar: :any,                 x86_64_linux:  "aca5f292747e077da8df3e1aad4a6a26c5a16b84157c37a8bc60c72dbe42d676"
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
