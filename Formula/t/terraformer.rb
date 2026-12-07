class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.13.19.tar.gz"
  sha256 "5c97f48ea084d68187e11636fd150f2dd5a087dd493cac6cf4811bffcb60f302"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "525c4fd9d63f992873a26723822fba6410f38c304a6d5ab3cab469b595f36ade"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9ddb93e72c93688569957e61533b824083dc10557343287781dd4dc5e7a6258c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9ddb93e72c93688569957e61533b824083dc10557343287781dd4dc5e7a6258c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "91a5bd76799e270cedda287c342397fa94e07b2fc78134f359cde526d92b61ae"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7c2e1d2b24feaea637ebb59d66d2ea983613c289f223385baca7fb0de99592da"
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
