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
    manifest_sha256 "f42fef834c567d762a2fc8148700e87709c62f05385fe33c8c69d878a6db2aba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e4b1ca62fb43fe346d8efa6a64305dc4f7117cf7d752bb2d1b01fdbaf768a29a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f3acb1e13e238878b6cbefb17843818bb79b743919f69158aeb2c04303cf85e0"
    sha256 cellar: :any,                 arm64_linux:   "05ce5698182dd627e259acfa614675da6f8001782cb429b55e0ea0831d77fdad"
    sha256 cellar: :any,                 x86_64_linux:  "37afce5b50897fa494c747f699078a1dc5014b00724a1dda2b42302d07b31aa7"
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
