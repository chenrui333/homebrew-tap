class TangentCli < Formula
  desc "Stream processing with real languages, not DSLs"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.5.1",
      revision: "f8ed9443e4528d9edd31fac808ea27bd42593300"
  license "MPL-2.0"
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4a2f274a2f9b085140f060f68f204011af1dc96b084e1fa56d53e556e5713682"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5e53664efacc1096c5f44faff06d077c8abbb1f362c901f8298041b216d52abc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "70e42e1c5f1ff96dc312f1766a33381f04fa0e357661f6056f77c95e06e31567"
    sha256 cellar: :any,                 arm64_linux:   "4acdbef5ecc897285d9ff3e07c5c73967e81470cc981d3529a499b741115c6ad"
    sha256 cellar: :any,                 x86_64_linux:  "3e0da16588b2bd2a4f791bab3b95ac90702bb109b1417a032557eeb240c21a14"
  end

  depends_on "cmake" => :build # for rdkafka-sys
  depends_on "pkgconf" => :build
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
    ENV.prepend_path "CMAKE_PREFIX_PATH", formula_opt_prefix("openssl@3")
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tangent --version")

    output = shell_output("#{bin}/tangent plugin scaffold --name brewtest --lang ruby 2>&1", 1)
    assert_match "unsupported --lang ruby", output
  end
end
