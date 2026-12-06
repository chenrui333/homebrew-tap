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
    manifest_sha256 "c5bd6d1b89ec58e3121bbb0a32c14c647e5fdc77af65bd9c01174d42a1ed14c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "928ddabc294287cdaed03cdd26cb14217b6c7ed3dc91f1e130be5b64a0761f70"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "928ddabc294287cdaed03cdd26cb14217b6c7ed3dc91f1e130be5b64a0761f70"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f9fbba7d46faca678cdb49eb2e7a063ed5070b8102a12be9aa1fee99edf4f551"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b72ef3c56b72ee60b00191dd9455ac0730296f20a55378683e424a0448d2bbe3"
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
