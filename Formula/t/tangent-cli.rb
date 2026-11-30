class TangentCli < Formula
  desc "Stream processing with real languages, not DSLs"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.3.6",
      revision: "db147c07921d14bbed197c13cd6e5e707388d029"
  license "MPL-2.0"
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7ac9500289a6710b4e47e2862e3db66c1186b0a55551b84ab22cfa6b12795a96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "01981476c4b12eab2eaa6d447bc7183364810ddf65d3a921e73e6676df0a9453"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4303cabef3f9642cff8562a24bb6c005207b50fe8f0a9887d233231728a46d79"
    sha256 cellar: :any,                 arm64_linux:   "a1a10f55edf067b1ce910d8912b2d08ac47372a548d98d092a7aea0953f8c6cd"
    sha256 cellar: :any,                 x86_64_linux:  "080807761efe90b45a6fdbaacd9adb96231a0369be13da9bd2bc4403edbe004f"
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
