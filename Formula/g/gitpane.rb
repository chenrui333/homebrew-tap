class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "641fd1fa69552bd9af993936ea448c74406b0e25013455f8ffe86862fd5a729c"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5d69b6f1a374fd1db4a05b34215af52e88d7093d072ca5a78876e78e2a79aa87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "396f98ada025075b20f1af1bb2022c63f3988bfb76470880142525f286760e5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f3db03fa84e5d8cff3c1f702ff9fed8381e361c8b597926646449f605eaec598"
    sha256 cellar: :any,                 arm64_linux:   "5d5d6e6b1e36c55022370b33e09194652ab6cbaf05f25480fb3cf6e934f23cf4"
    sha256 cellar: :any,                 x86_64_linux:  "d449a2758d5772117729f5cb3f2e55183de953e9e1a5688c8a84456e7f1fce8b"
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
