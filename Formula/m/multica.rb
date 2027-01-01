class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.19.2.tar.gz"
  sha256 "fe74fe557fbcdf6ed7c841776590fa83fae4091291d7324719be124d00e952cc"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ef475fa685102507f5083f707af830d85b5cf5167f343e5654e031d11f351a5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e23736ea033f052d9a04f22a0927da3f4daf9627e8b03870a441457a3166139b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e23736ea033f052d9a04f22a0927da3f4daf9627e8b03870a441457a3166139b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "64ed722d181083836fd711048cd10a7744e21e10c68682c16e6b0b86ceaac123"
    sha256 cellar: :any,                 x86_64_linux:  "9a77b0186f3ca6182c5ff461a162fd40af86977d59727d235dfbacbd3faba484"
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
