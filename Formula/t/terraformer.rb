class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.13.20.tar.gz"
  sha256 "d99e258a7d41d3eb2ff92c77f6bd0c9fdbadc4ef2333f7e48dfa5490c69911a7"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "27dc8bbf572e5a4b5d744dcefc3be5ef34f0bdcccab539286f9b986f75777ecb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "552f8cd3c0e988ab1c51b8d76ebb429ee67ad62ce1ef2a21d6d4a94f170ffff3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "552f8cd3c0e988ab1c51b8d76ebb429ee67ad62ce1ef2a21d6d4a94f170ffff3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c322f92e7c754bd4397e5e8eaeb2219d79708c1c03abc763ab6e940f7898fab5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3d559ce0ac0af17e71abdaf0a2faa1ec9d9e75092f8052f09ed6596073fe6f17"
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
