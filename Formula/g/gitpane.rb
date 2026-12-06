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
    manifest_sha256 "1ff3ef5d2fca35fabac4b8d75736a4a7eea07b625d86dbbe8fd6c02bc6e4d494"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "446e64cd31513db1a252d38b4722e50f53d7bd83fdd2f3445ff35e99e5372446"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "31bb3d63a5006788d1707074afa080e946a2dc4ccd841b37c179d02b9ed24a5e"
    sha256 cellar: :any,                 arm64_linux:   "cff8c11b96d515e2f1c3fdfb59c3ea77500db8f9c602b3a4ada8ac7638ee3286"
    sha256 cellar: :any,                 x86_64_linux:  "701d7deff5a309b2073c5dfc8b1e9876ec4677b313a885e7080108991dc05590"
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
