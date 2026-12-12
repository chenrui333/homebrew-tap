class Gitpane < Formula
  desc "Multi repo Git workspace dashboard for the terminal"
  homepage "https://github.com/affromero/gitpane"
  url "https://github.com/affromero/gitpane/archive/refs/tags/v0.21.1.tar.gz"
  sha256 "f23b34c0cb9f677d6ef18e77d40e27360d371ff0c3fed1dbc81c8c2a201b6c91"
  license "MIT"
  head "https://github.com/affromero/gitpane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f10a9021999ca1341c1ebba3deddb463431cfa687181d707e206899c51ec16b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "12bef75ea69d19fbb36e04a8d4b086c39532f2bac2394b39397eafcfce0f2add"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9eb8edc3e6e42fe97233f5cd502df698a2a41365fc2298fc197a3735caa66196"
    sha256 cellar: :any,                 arm64_linux:   "9e900a07d7216424902ce8c1f4e224156c06bb8ab118b6dda99c3ce532dc468e"
    sha256 cellar: :any,                 x86_64_linux:  "57fe5916aa3101a2088e056c97df877e9719ca19d7e03fa40491fb6808798206"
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
