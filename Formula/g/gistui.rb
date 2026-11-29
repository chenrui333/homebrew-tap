class Gistui < Formula
  desc "Terminal interface for GitHub Gists"
  homepage "https://github.com/akunzai/gistui"
  url "https://github.com/akunzai/gistui/archive/refs/tags/v0.25.1.tar.gz"
  sha256 "2abc2572b43812a9b8a7f9a7186bf288fb47ad15a095ba6f133a78116f0778ac"
  license "MIT"
  head "https://github.com/akunzai/gistui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cd6ccc2c19ccca59583addca00845c6073ee2b0c22efa7b684a07eaacb1a6580"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "180765b03ea56ca9cfacfec86f21e3004a231c1b9a23e3396045d47b5d618f6b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c0c19807d02e4946dfba849d8660172a589f238c529e99d58793852c91f4e515"
    sha256 cellar: :any,                 arm64_linux:   "e90e432e4e8796d97f8521b037a8e01d011044731cee854d12fb44581a1839af"
    sha256 cellar: :any,                 x86_64_linux:  "e21cc0c54e4b1c64546c3fa8a3ebdaf7369f8abacdfecaebd5fe2fe6129982d0"
  end

  depends_on "rust" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gistui --version")
    output = shell_output("#{bin}/gistui #{testpath}/missing 2>&1", 1)
    assert_match "path does not exist", output
  end
end
