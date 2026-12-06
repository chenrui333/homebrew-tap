class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.20.4.tar.gz"
  sha256 "bc275f4ec958fddb81f5a1be6355e598460bd891bb9cf7a3a884cb7b79fc8aa3"
  license "MIT"
  revision 1
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "261489befbdb425b384c324f99e2b70536b53758970ddcd7cfaadc51b025f5b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0750b0a0a55a8e817371a44711a2011d4ab1e87dfd0c29c253432fa9d3a9d803"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6f59368f7fc92f309f605d850fd97c54056e7768db86bf9956f75e6c64467579"
    sha256 cellar: :any,                 arm64_linux:   "546533b0a0747148e488d24a20caed1541105f7fee258d239ef61efd648c7b7c"
    sha256 cellar: :any,                 x86_64_linux:  "f1ff89376c9ba98c75b1749a79a5e51d496c37612528af492810e65097102b9e"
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
