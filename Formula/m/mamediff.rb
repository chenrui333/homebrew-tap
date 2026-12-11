class Mamediff < Formula
  desc "TUI editor for managing unstaged and staged Git diffs"
  homepage "https://github.com/sile/mamediff"
  url "https://github.com/sile/mamediff/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "ecf36659ed600c3a79c59c37725c2d4fa3beefd93c7c0eb4ce4c365a8716a2f8"
  license "MIT"
  head "https://github.com/sile/mamediff.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dd523c53b0a38b32d9207698096eedc131c156af212df2f302bd5fd0c69fae3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ff987ddf8fbbeb2a6c642c78bf98c8af082ad00eba817b879b8a25122a24da8f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1bc48d384cbd6cdf659338e9d7d06e22db291e864e04c021e83662c59ef4b6ef"
    sha256 cellar: :any,                 arm64_linux:   "b61ad2716a4b74d3b53e86676fdf12727a0b176a54411fde33665ac184e3872b"
    sha256 cellar: :any,                 x86_64_linux:  "afcd07bd0cb1f327c83358c52892c65ff1a2e91399ca053ad22d466e9ff9e6a1"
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
