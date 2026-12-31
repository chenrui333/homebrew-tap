class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "085e1ad288e42b52cf796c0557bb0bb2d76d5a0bc1ed2e5ad2deac5283306a99"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5d957f56eafd95288db4993322e154f300e4a34b63d19adaace7e02f959acce1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c00aa62a624b12a3212cf391385a4475f336854dc940c6d9d66172f4d390fb9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7db2eedc2b2f11a929df9228605a211357981920b62b54f162e344dc17249429"
    sha256 cellar: :any,                 arm64_linux:   "0aa93343ea3aa54e7c5f21c987be1e7b902ef29f8944970364f1498a871ca196"
    sha256 cellar: :any,                 x86_64_linux:  "f1fa4e0d95f4527daef3b376baafb00022d32165321ab4018a6f8daedde954f2"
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
