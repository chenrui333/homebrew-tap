class TangentCli < Formula
  desc "Watch cloud audit logs and Macs for break-ins with a local LLM"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.6.0",
      revision: "7f1ec8cf39dcadb77e0ccd1984edd3445d870b28"
  license "MPL-2.0"
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f15559ecba40a1983a19f3431c246c0ca831b4bfae9b84982632b927806cccdc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fcb9114d85e074c752510ace6fa2c8bbff42583fec5f4c6e1919bc70dede9432"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ef131c67be2d2485fb5d0f2289c2b4ebaacbb56b9aa5bf3b863f81911cbf3ccb"
    sha256 cellar: :any,                 arm64_linux:   "d5a4b3f677dcce692f7d18c0417480965b50c8963e35c79137e8d265190a581e"
    sha256 cellar: :any,                 x86_64_linux:  "f1b1d48aa213b188201afd59651c41be58fda6a3f01c766a00cf0b8840a634c7"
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

  def caveats
    on_macos do
      <<~EOS
        To watch this Mac, `tangent up` also needs Tangent.app, which this formula does not install:
          https://github.com/EthanBlackburn/tangent/releases/latest
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tangent --version")

    output = shell_output("#{bin}/tangent plugin scaffold --name brewtest --lang ruby 2>&1", 1)
    assert_match "unsupported --lang ruby", output
  end
end
