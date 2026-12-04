class TangentCli < Formula
  desc "Stream processing with real languages, not DSLs"
  homepage "https://github.com/EthanBlackburn/tangent"
  url "https://github.com/EthanBlackburn/tangent.git",
      tag:      "v0.4.1",
      revision: "512c18fc8d56ad69182e9b11a64906b6791f0f30"
  license "MPL-2.0"
  head "https://github.com/EthanBlackburn/tangent.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8aac99df99804607c292d6fa78b47421d074548ed483b356230da68faed13b1d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "163b95a0582acd8d8bb4b33c042f05260d0cee849d6c9776cc6766c7f622eaaa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "391ea110515dc5498ff2f56a7a640985da2cb29fe73d8b3eb1c2bb2f2ce74747"
    sha256 cellar: :any,                 arm64_linux:   "079a3aaa34f129ac4420ebc524dd5332f953bc5967084f05799e4937ab20a364"
    sha256 cellar: :any,                 x86_64_linux:  "e4c620395c5a854e4321ed348fbaa021eec4735ce38f47ce807c7de61fcb072b"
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
