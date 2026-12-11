class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "4e6566d1f8ff3b08fc5930b9063bbb18b55a461b46c2c97b147dc1dce4e28bab"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2d22297124378c547e86df4ad980249f0ff30bc64005eb9c0ebeb3ba531358ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9b3d2b9bcd52e342bacf8f021bdfb7c7b126a827a8361901f4a75ad35c294b3a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9b3d2b9bcd52e342bacf8f021bdfb7c7b126a827a8361901f4a75ad35c294b3a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "45bb983eaa102981f91a26b9bea81b679b43ba558dab9ac07063268d142875b8"
    sha256 cellar: :any,                 x86_64_linux:  "6588dd3c838a11f4dd256679ef1dcafb4f51f13f51eedab5d8a5596671556183"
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
