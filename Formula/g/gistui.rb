class Gistui < Formula
  desc "Terminal interface for GitHub Gists"
  homepage "https://github.com/akunzai/gistui"
  url "https://github.com/akunzai/gistui/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "69bd832cd6e86da9f91405888730d1493f6b68334ab1fd2367582f3a254a0d05"
  license "MIT"
  head "https://github.com/akunzai/gistui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7149982eb0e4e7602239021eee97a700700c74f00f956c224226867575b8ddef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4e59d4c332b2f106de17b1b27206d8c3d6d7dfd0fd6cc62064940501b5c4fac6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "122b3e0e5e50b8ea747214e496ba57468d86218d0156c547b7fc69ba947c2dd8"
    sha256 cellar: :any,                 arm64_linux:   "d40e5222a4df99c533d478ffee6a1d11b96c3e9705d27f260f2660f37b20473f"
    sha256 cellar: :any,                 x86_64_linux:  "d3958b6ab61a47e875672141baaf3e4ab5c17d540b3fc4d37622e74b4b290a55"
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
