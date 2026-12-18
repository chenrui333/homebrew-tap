class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "641fd1fa69552bd9af993936ea448c74406b0e25013455f8ffe86862fd5a729c"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c6b93455464febb1adc754919d8a0cb273a4a7d8a52d2c63c79dd1e2e2a25670"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0e6e77c3a927bb40f83ef57c24dc143904932a9955aad28ad8d70dba33de1332"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "da80b48987b13de3696d2a963887870e50a40a040d157feec4699e8f18826e35"
    sha256 cellar: :any,                 arm64_linux:   "4185836cccff65a412089044db2bf02514da822bba3e25078dff79386db66767"
    sha256 cellar: :any,                 x86_64_linux:  "59396e31df2876ae85ce1e93898a01f052421b749aaae8ed429fca5d10387db8"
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
