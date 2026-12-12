class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "4e6566d1f8ff3b08fc5930b9063bbb18b55a461b46c2c97b147dc1dce4e28bab"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "57658a9a5716c50aa39c560cab6040213aa589dd5060dbfbd9a7747ba97b99db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8da4bf23f4f4cb5601ad9ce696537e79d5c551ac6cb37c2cb6b657249a3fced6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8da4bf23f4f4cb5601ad9ce696537e79d5c551ac6cb37c2cb6b657249a3fced6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "785a01528d7df2f19ee44571d6d3146414c6f4ca16bb201a9968b914dc1cad2f"
    sha256 cellar: :any,                 x86_64_linux:  "cdfd30c6c72d23423d816ea0fd87fc40a7b564e62b7bb5081c07d3c78c12eba8"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "server" do
      system "go", "mod", "download"
    end
  end

  def install
    cd "server" do
      ldflags = %W[
        -s -w
        -X main.version=#{version}
        -X main.commit=#{tap.user}
        -X main.date=#{time.iso8601}
      ]
      system "go", "build", *std_go_args(ldflags:), "./cmd/multica"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/multica version")

    system bin/"multica", "config", "set", "server_url", "https://example.com"
    assert_match(%r{^server_url:\s+https://example\.com$}, shell_output("#{bin}/multica config show"))
  end
end
