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
    manifest_sha256 "18fdf7a423812952f2326df295199429e6a36bff85c8c77bfec9e562f23f6ef4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0038bac22df703911111068b0a807996454a802787d390018f0c3463bc495777"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "87986138d635dbfd296a7097bb5a604786cc7a08f017661e513cde9549df91c0"
    sha256 cellar: :any,                 arm64_linux:   "eb56966edb58cdae5c1161b3a6539ac690b4e5c0a36a2495d21f5b3a21751900"
    sha256 cellar: :any,                 x86_64_linux:  "f6ca1bb6135cd613e68e91afcbc38fff1e0308d35728552d3a36a79fcf163c70"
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
