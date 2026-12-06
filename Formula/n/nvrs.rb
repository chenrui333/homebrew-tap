# framework: clap
class Nvrs < Formula
  desc "Fast new version checker for software releases"
  homepage "https://nvrs.koi.rip/"
  url "https://github.com/koibtw/nvrs/archive/refs/tags/v0.1.10.tar.gz"
  sha256 "67305ede8d833c1c7d449863c904c485ed3cf9ae32b9f976bfaee5108ad244b8"
  license "MIT"
  revision 1
  head "https://github.com/koibtw/nvrs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c7126eae50953e703073168ba28a4967bc1e5883e6cf87eb5f98891a03ebe979"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "52c13f253a764fa228dde4b622853cc98d82c65ee3b3e2d505815f6822899f9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "57dd702253071fbfd17b8122983c39abf507af6293669d3e60085ad498b61857"
    sha256 cellar: :any,                 arm64_linux:   "1358aad7942992937350763aa243ae2629a39c45f86f6a758f71ebff6b686951"
    sha256 cellar: :any,                 x86_64_linux:  "df8ba24140ed27338969e3cd6a3c083c89f421e1576bde7bc5c05236023a78f1"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--features", "cli", *std_cargo_args

    pkgshare.install "nvrs.toml"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nvrs --version")

    (testpath/"nvrs.toml").write <<~TOML
      [__config__]
      oldver = "oldver.json"
      newver = "newver.json"

      [brewtest]
      source = "shell"
      shell = "echo 1.2.3"
    TOML

    assert_match "brewtest NONE -> 1.2.3", shell_output(bin/"nvrs")
    assert_match "brewtest NONE -> 1.2.3", shell_output("#{bin}/nvrs --take brewtest")
    assert_equal "1.2.3", JSON.parse((testpath/"oldver.json").read).dig("data", "brewtest", "version")
  end
end
