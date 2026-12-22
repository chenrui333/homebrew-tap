class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "00c2d33971156893e34f6880b839663d7d09a6d218cec9cc5900eb5a37463c06"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f35fc29a80b33d8cc225c718995e24120a9a21cc4c37bcc528b17a428cd7cef3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ac290a6b765654319e722956a5dbb46acc5816933eb447ef40720e7805278233"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4e1ced16c723f556fa6cee4c4e5ef0b61b6a233bcb40818f3c8436e5aed9c037"
    sha256 cellar: :any,                 arm64_linux:   "c4eb1d8c9aef3e97319f229d2d5a674e39ec16b080b5dad3ee8d6cf7582ca12a"
    sha256 cellar: :any,                 x86_64_linux:  "02929be60b9ff5e2c16bd634842decfa4105721803185cbfdf7005924167e51b"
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
