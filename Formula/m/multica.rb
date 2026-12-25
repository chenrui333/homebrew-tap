class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.17.4.tar.gz"
  sha256 "dbc6400ac1c3a3e93716f62dea4d81681da686e818ba2c6f617fee334f54f2bb"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ffd75eb10afc387851d9af3f9da6fc70bfbcf897715757756f585d03c804cea5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "73fcdbc900c2284c277aa0a5043707c91e65460c8c4cd15631c55932570cede8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "73fcdbc900c2284c277aa0a5043707c91e65460c8c4cd15631c55932570cede8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d79e5c151beaa05ede976f584d0f6ad2a3b1a1839d26ee50d77a43487d65939a"
    sha256 cellar: :any,                 x86_64_linux:  "4e3db003f68667cabd18d4cb643a5727de3772ce8d227e1c41f0c60c453cf7a8"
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
