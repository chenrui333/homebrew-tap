class TangentCli < Formula
  desc "Stream processing with real languages, not DSLs"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.3.8",
      revision: "8f0cbb4adae8055c36d4ef71b275c88e7a01b85e"
  license "MPL-2.0"
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b9a8619207fdd3579abb508266c1d6b5ac660896fa569f1bde859d8021599e08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9e9ee5f6520c04cbb24678498c1d24e1a6bde4d3442b38d33872e7614c5a5cbd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0b90667f9bfb4aae070917a6a9ca64ff6e8a323ba3043e740a4d6f7aa436c1b1"
    sha256 cellar: :any,                 arm64_linux:   "41ece7eece8cfc869561319402411434999261fa12a1dff7089f16e008a3f580"
    sha256 cellar: :any,                 x86_64_linux:  "54f48a17c9b64c2b65f15c593910f6cd56c46234a3d44c91befac70c88b277ce"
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
