class Gitsocial < Formula
  desc "Git-native cross-forge collaboration platform"
  homepage "https://github.com/gitsocial-org/gitsocial"
  url "https://github.com/gitsocial-org/gitsocial/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "3661f3f2dbaf6d7624c96444484e8c4716ef394af01e6f3a2c6649a9ed5ab1c7"
  license "MIT"
  head "https://github.com/gitsocial-org/gitsocial.git", branch: "main"

  # Upstream also has tags such as `pre-website-s3-cleanup`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a0b687269323f046519930ecaeb192412396502db3b657ed52d3aad784c1029f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3f15eab7d86f632fc856b3920daecfdfb27b18733f8adf42c75a286bdf01affc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3f15eab7d86f632fc856b3920daecfdfb27b18733f8adf42c75a286bdf01affc"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "195ab8178226fd88ecb180de38b1f003f2812ce42892140be33d1e2f4e0d2256"
    sha256 cellar: :any,                 x86_64_linux:  "bdfb0bfbb895474373060c435d109165977d061c83ce4a3a2a2de62df481ca1a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cli/gitsocial"

    generate_completions_from_executable(bin/"gitsocial", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gitsocial --version 2>&1")
  end
end
