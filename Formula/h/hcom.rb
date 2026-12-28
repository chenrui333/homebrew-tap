class Hcom < Formula
  desc "Let AI agents message, watch, and spawn each other across terminals"
  homepage "https://github.com/aannoo/hcom"
  url "https://github.com/aannoo/hcom/archive/refs/tags/v0.7.32.tar.gz"
  sha256 "24e951cbbdab8d312526a496558377f2d69ba6bbb9f45c0bbe5ed9b2652a00ec"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "436d00b9226f20d262afcb95be55651318431946eefdcfd4cb96667759989b98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b9249d8bd42a23208d05bbeae7bfa51e59d71a8e290da374ffc521f62c942b4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "12be8b0f7a37a7b36b23691f042c01a7c934b437ab5eb7e7451c6cd336bc1b72"
    sha256 cellar: :any,                 arm64_linux:   "4490f295d6b841a276da8d5aec418b23647960ba14cdd2ddb2a7c0217f0b1211"
    sha256 cellar: :any,                 x86_64_linux:  "c6d0b27ddf1a8695a3d4481b1b462bd7567e64721785946d1851ea0b1782dfb3"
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
    ENV["HCOM_DIR"] = testpath
    # A fresh update cache prevents the detached online version check.
    update_cache = testpath/".tmp/flags/update_check"
    update_cache.dirname.mkpath
    update_cache.write("")

    assert_match version.to_s, shell_output("#{bin}/hcom --version")
    assert_match "Terminal set to: tmux", shell_output("#{bin}/hcom config terminal tmux")
    assert_match "Terminal: tmux", shell_output("#{bin}/hcom config terminal")
  end
end
