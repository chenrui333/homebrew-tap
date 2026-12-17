class Mcpd < Formula
  desc "Declaratively manage Model Context Protocol (MCP) servers"
  homepage "https://github.com/mozilla-ai/mcpd"
  url "https://github.com/mozilla-ai/mcpd/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "3fb498195ba36ccf11908517892d0c4082c7cb05915db87fb56c016104e93561"
  license "MIT"
  head "https://github.com/mozilla-ai/mcpd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "536982b1b40e1101e3eff367962f6bf8e1c1902cd463fa4ce07018463843b311"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7e07fb1123ed782d6ebbf28a0a99580b53e6714f529f196e9a3ba084ea2640e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7e07fb1123ed782d6ebbf28a0a99580b53e6714f529f196e9a3ba084ea2640e7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4fed71106ba6ed606fab1cc6574d832e8ec6aca776d75e199df188f5e66c09da"
    sha256 cellar: :any,                 x86_64_linux:  "a715848a5645e36223f8b176b9abd46d1d72fe54ade067be3c135efda906f179"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/mozilla-ai/mcpd/internal/cmd.version=#{version}
      -X github.com/mozilla-ai/mcpd/internal/cmd.commit=#{tap.user}
      -X github.com/mozilla-ai/mcpd/internal/cmd.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcpd --version")

    system bin/"mcpd", "init"
    assert_match "servers = []", (testpath/".mcpd.toml").read
  end
end
