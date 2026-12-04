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
    manifest_sha256 "f97774d883ee9e79e1abec3b78ef1079510d2271420e56bb881514e49c5800c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "07a1b994336793e8aa68c68c2aa43bd29254e76cd82c595090e07956369ac7e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a88c45697517ea080d259b3be3719178204601c7af12782410352c6435faf89b"
    sha256 cellar: :any,                 arm64_linux:   "a1affd08fb1a959522ac95e8517abd3556073f51b2176eaa203fd38bdabbd633"
    sha256 cellar: :any,                 x86_64_linux:  "e57594201449851c28becbe07892dc86e01507a964d44c754dde0211b2c04cbe"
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
