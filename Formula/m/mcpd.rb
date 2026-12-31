class Mcpd < Formula
  desc "Declaratively manage Model Context Protocol (MCP) servers"
  homepage "https://github.com/mozilla-ai/mcpd"
  url "https://github.com/mozilla-ai/mcpd/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "3fb498195ba36ccf11908517892d0c4082c7cb05915db87fb56c016104e93561"
  license "Apache-2.0"
  head "https://github.com/mozilla-ai/mcpd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "110f45814b450eef3b249f5b73667e164ef75920a4272c81298f14173756fabb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "739189534d59d57a4396b77318891ccc83489eceb83d2ca3c08642079a357bf1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "739189534d59d57a4396b77318891ccc83489eceb83d2ca3c08642079a357bf1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "031c917ae5b2d9734424900d602c8e70f80c8db3e6acf7a2517c67df37d9ca4d"
    sha256 cellar: :any,                 x86_64_linux:  "804ddd6e57a1ea2ad5bc17aed1fdf1eccad5a872085af1171c1aa329e372ab22"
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
