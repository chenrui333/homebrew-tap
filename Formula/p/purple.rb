class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.34.2.tar.gz"
  sha256 "c954d5093cdce0bb9725d25600f414da10f1f75bb5abfee9a47811484588d225"
  license "MIT"
  revision 1
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "99de51bedd7cd34e57984d6f26666a65ba038a4915e8e6dc71c5eb6667908eb2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "999ba45623c73b21724a34f9e7aa11ad23a7048b0145126d1bf6bdb833eb2875"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "833b44ffd5c1d45f14e286857d2d7ade30c815515f1a253ef773572267d8a847"
    sha256 cellar: :any,                 arm64_linux:   "c25b8fd227eb0eea208d0c51aefe6cf628fba5a9973d426cf15e4dd31ec74b46"
    sha256 cellar: :any,                 x86_64_linux:  "d5c3237d746d3b6764f795217a7b4ffc498d0926dddd9d9a82f54e77cc579a65"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4") if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/purple --version 2>&1")

    (testpath/"ssh_config").write <<~EOS
      Host tap-test
        HostName 127.0.0.1
        User nobody
    EOS

    output = shell_output("#{bin}/purple --list --config #{testpath}/ssh_config")
    assert_match "tap-test", output
  end
end
