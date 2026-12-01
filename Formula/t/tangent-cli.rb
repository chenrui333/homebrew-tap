class TangentCli < Formula
  desc "Stream processing with real languages, not DSLs"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.3.7",
      revision: "9ebd78ffbef2e666fb9829f2af531259fe2e081d"
  license "MPL-2.0"
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "043979af2de30e0d0d45e127f7f207d011ce62ef5b03300acf3955fdd5ee48ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4655884e206c6b6a2ebad8deb474fdc465452eb9811391cbb456c58d988fb463"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0917fb86f46c199193629c7c3e38c41114632c938858709dfc957c03ae4aa254"
    sha256 cellar: :any,                 arm64_linux:   "2ee767744986499f7154dfcc01c2de42d2191165c30494f5b6387952ec6e98e2"
    sha256 cellar: :any,                 x86_64_linux:  "75e60619681d0de2257f57c4b8924a912828ae8afbdf5e6c66c39785ca85a451"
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
