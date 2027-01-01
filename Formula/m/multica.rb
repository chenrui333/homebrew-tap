class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.19.2.tar.gz"
  sha256 "fe74fe557fbcdf6ed7c841776590fa83fae4091291d7324719be124d00e952cc"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ace8d4a94e7fe5588697669c173b131ae0e5b8d76c0e469db1aa2ea1c8eabcc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6a6ddaeb507c9409b4c4f15e0db8c832627ee9969a54f2b7bdec0a7e645dbab6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6a6ddaeb507c9409b4c4f15e0db8c832627ee9969a54f2b7bdec0a7e645dbab6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d70729c53a0b9adb0fc96bf204507961d1225f56527b747718e5a3e6a2f32918"
    sha256 cellar: :any,                 x86_64_linux:  "afdaa8c28d0243365e8d5c4e9d26de43e02052e3d1cf297a6a81b78c952c27b8"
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
