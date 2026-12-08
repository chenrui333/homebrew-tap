class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.35.0.tar.gz"
  sha256 "c16f35fb15edf31c89c6d3ca9f46cee798ae37a1683fb0ee3cffa7a1491c550f"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a0bba1da85553c27a1081f12274a3159f71ef098c1ea56dbab0a354f53d2ed09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3b28a2ffd885fdee3e62191acc95003032d2639e1868324ced21ce695a22565f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f5428b2aff10acd5db53275c2e3dbead586cf5c7af330c2ffc3f27d061c35607"
    sha256 cellar: :any,                 arm64_linux:   "0cee16dbb3a61d71e7ff3855e6b9973f8c8ff08fef94f2e51c26f8c866f69ab7"
    sha256 cellar: :any,                 x86_64_linux:  "c3a2a8c055fff69de327305b698965d845d8f02cb851b95294ac78ad86d3120f"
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
