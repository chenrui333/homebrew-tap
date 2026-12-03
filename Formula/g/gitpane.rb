class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.20.4.tar.gz"
  sha256 "bc275f4ec958fddb81f5a1be6355e598460bd891bb9cf7a3a884cb7b79fc8aa3"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3783c0723af65b72384389a0f7a942dcaca682ea1461de008bbcb3eac1b1e103"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "65c7b54765880c906fcc41872c792744ade4fa3be5c6ca98e082499f02e68405"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "199552c9a1936642616e2da3709469e2f0d7a271ae39788c920855b0ba725959"
    sha256 cellar: :any,                 arm64_linux:   "22a9c9983e1631f76f404fcd574b5aa9faeee10725637a4823ea91fba550e02e"
    sha256 cellar: :any,                 x86_64_linux:  "79e9d468a9dba53e6eaf552a0298ad875fc2053b6a6b7de83241b0554a925bdc"
  end

  depends_on "rust" => :build
  depends_on "openssl@3"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@3")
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
