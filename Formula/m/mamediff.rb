class Mamediff < Formula
  desc "TUI editor for managing unstaged and staged Git diffs"
  homepage "https://github.com/sile/mamediff"
  url "https://github.com/sile/mamediff/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "ecf36659ed600c3a79c59c37725c2d4fa3beefd93c7c0eb4ce4c365a8716a2f8"
  license "MIT"
  head "https://github.com/sile/mamediff.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "557fff29b3872a78658f64d8a359a5e8bb28edcc5883b0f518c8fdb9da2c4221"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0848a2af4bd7e9b9c72f0eb0a02dac52a1dc36c2e3b3d6369d1a36cccdaafa26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a31a5e940e62c1eb3aab21958b2ecbedb8e4c3edb0bc5c14f9afa9cd1ddeff18"
    sha256 cellar: :any,                 arm64_linux:   "10f829e8faa3a7de7b08dc46d7b2b3d15d7db607c5d1859a0b6a48690278cddd"
    sha256 cellar: :any,                 x86_64_linux:  "e3e0277ab038f47714d415b3a8cd5c6bc7ad5bf6a927101c65fe7c8c62d79cfe"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mamediff --version")

    output = shell_output("#{bin}/mamediff 2>&1", 1)
    assert_match "no `git` command found, or not a Git directory", output
  end
end
