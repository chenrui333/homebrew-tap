class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "a11a4697f6af57b5963f96c389f4320818d2961cfbd9118ab1a5b385d6eaccfd"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "647fa95f320aa002ca6ccbf7c258f2a19c280947c8563a314538e4f1f2e50c24"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "23676f9ce5887906417239f7c592031c6c3061b307d1c0aa747cc1e16719b42f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c892571acc0469e44b8fee6947781ae1863e3e1da15dddf7d843b62e41ee2000"
    sha256 cellar: :any,                 arm64_linux:   "0a2c6b5a807a6c9393e86dfc0383e05b267156284adc578c66f63fc7a6772f43"
    sha256 cellar: :any,                 x86_64_linux:  "29ed123fb92076615630a88c00fa499369c553c9972953c3bece5940726cef6c"
  end

  depends_on "openssl@4" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"gitpane", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
