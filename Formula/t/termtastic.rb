class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "fc62fd73c422a6fff96318247c1610292ed61d013fc1511875a245b42a5130c3"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5e2e7c2497b131e5383be1b43b90f7971fea38aa8894fe5e4d00b8572ab3e6d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f672081338fdf9f7847d826e340632420adf8d69d4066f3d7d6e46cf67ae0665"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fcfdb2f387c650ad4773cb8f943ce0d27b57facfcf403d22d3ea643ef8dcd66b"
    sha256 cellar: :any,                 arm64_linux:   "8ab7636926bf909003a217b1a4c934d599d3b86b2afbb119b7ffef001557ddcc"
    sha256 cellar: :any,                 x86_64_linux:  "a07a889911f5df294e30c6cb7a5af9ff5c6fce974f333a77856d0cc39aff09e5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["GIT_REF_TYPE"] = "tag"
    ENV["GIT_REF_NAME"] = "v#{version}"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termtastic --version")

    # Fail before radio discovery by making the application data directory unwritable.
    (testpath/"blocked").write "not a directory"
    output = shell_output("XDG_DATA_HOME=#{testpath}/blocked #{bin}/termtastic 2>&1", 101)
    assert_match "initializing rolling file appender failed", output
  end
end
