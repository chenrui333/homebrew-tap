class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "70442aea0ec22e80fb42fffebc1d327b0bfa2772f678ca2dd639a5c12947e2e6"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "71797e8833923ec085514f1ed25a52cbc07aa01006c32495ce5ebb5981010d2a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e643ea6483447c0dae039651aed118ff87e5daaf7140a812fdf603dfcb74670f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e643ea6483447c0dae039651aed118ff87e5daaf7140a812fdf603dfcb74670f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ddd472af29b65d532b4fb42e69d58176d776368d13fa89ccd4a84420c7460c50"
    sha256 cellar: :any,                 x86_64_linux:  "be2ee218f6fedd3b5fd8ad4efa6e3e188e262ea1e717b8a9aa012c45b6c35abc"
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
