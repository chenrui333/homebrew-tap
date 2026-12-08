class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.14.2.tar.gz"
  sha256 "e435111bad066a636c8d9f7492208195efbcf0785943e392cd875a56207cf135"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fb79b6561999de0b8f332c0613c418554c662521f42192d6883172f903ab6b55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1744746eeedd8f01b17bd043b70fcac4a015ead6c7e96909b65593f7d1e41513"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1744746eeedd8f01b17bd043b70fcac4a015ead6c7e96909b65593f7d1e41513"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c33f3e83b18cb7c83a4dafeb9969943090c8761e19e6411da60b63c64f671ece"
    sha256 cellar: :any,                 x86_64_linux:  "0c48cc60798735a0a0afc78e6c178c7731c5fc78677c46ab7ccc23be994ee696"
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
