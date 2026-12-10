class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "a11a4697f6af57b5963f96c389f4320818d2961cfbd9118ab1a5b385d6eaccfd"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3b51f5aafc4c84ff7dfc3ae0bce3863eecff6f74e82fde64fb3cb6839b2a5201"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1374648d10aa94e6745533cc63fcba18ff4e6f36640a67d9ebb9441c2ea0915c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "75cfff7156a20a845852cba7c82da8fc16b8500444afd7bcbc479888f00ca364"
    sha256 cellar: :any,                 arm64_linux:   "59a59492a2548601c7cdc1a659a6e4a7017179028e01ba245cc773b7a55a31e6"
    sha256 cellar: :any,                 x86_64_linux:  "c28b0d0fd2572e3fd6b86ce2531a7b40cd7d47ed173b40e2bed3a6a8d1f5f89a"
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
