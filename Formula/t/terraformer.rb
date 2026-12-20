class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "0f28ea904e2a583746b783861ee2d4a0da1cbdb2a6b250776c89d2ad38f9071b"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "61a8da52efe4bb5eece89441033d1af4dfcc5735f30c4336c3c216dbe2dbf15e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a6c74b4b7f02cc2c01e4263539872e58716008887205923da3f3959f3847f109"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a6c74b4b7f02cc2c01e4263539872e58716008887205923da3f3959f3847f109"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4fb9f7dbb3e02342fc4b30d18f108f888b9585acf2cb674ceeb09acf8fe72157"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "68598254170aef506e13cff7a4b527ed5a648c1822743762aad06551c45bfb2c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -s -w
      -X github.com/chenrui333/terraformer/version.Version=#{version}
      -X github.com/chenrui333/terraformer/version.GitCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/terraformer version")
  end
end
