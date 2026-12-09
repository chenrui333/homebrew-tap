class Mcpd < Formula
  desc "Declaratively manage Model Context Protocol (MCP) servers"
  homepage "https://github.com/mozilla-ai/mcpd"
  url "https://github.com/mozilla-ai/mcpd/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "e99b5b64c5646694295d6612476649c68c180bab91b5461a376b7a6b293f2cc7"
  license "MIT"
  head "https://github.com/mozilla-ai/mcpd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "56d142d0fd6b35f58693e6a42f6c7e16606e3f5ff99441d9bdbefc1bb3bd1c0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2499825f5ca5d93ee74414db9305266ef3123dbcf102515b51f331ef234ac415"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2499825f5ca5d93ee74414db9305266ef3123dbcf102515b51f331ef234ac415"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e5198fe4d967ea4a6555f5f24f649564e66644778e30cc8b101391824f5a7d32"
    sha256 cellar: :any,                 x86_64_linux:  "555c8a7e8a08e588964be3c59f8956916877ba68df3c3d6de86760d7fd1ed74f"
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
