class TangentCli < Formula
  desc "Stream processing with real languages, not DSLs"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.5.1",
      revision: "f8ed9443e4528d9edd31fac808ea27bd42593300"
  license "MPL-2.0"
  revision 1
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "13ba01dec7789587c0e6abb5f89839fe325c1476c3cfc4a1cef9b1b507b12007"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "37b530981eb755b829915e27fe5421d3bbb23d8d4136163799c91809cbbf2f5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "909eeccf22afd29037c98b3742043aafef1bd449dc750c1a2c361f5ded905965"
    sha256 cellar: :any,                 arm64_linux:   "32f1b0d164594b77bf4c44220cdfec9fd1aed8d2a89e9f65db30e7bf61f462ad"
    sha256 cellar: :any,                 x86_64_linux:  "cf34ed03eba01f90b30b566caa9beb6509162f1a3cd0a51ea29c9ef0857670ff"
  end

  depends_on "cmake" => :build # for rdkafka-sys
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV.prepend_path "CMAKE_PREFIX_PATH", formula_opt_prefix("openssl@4")
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tangent --version")

    output = shell_output("#{bin}/tangent plugin scaffold --name brewtest --lang ruby 2>&1", 1)
    assert_match "unsupported --lang ruby", output
  end
end
