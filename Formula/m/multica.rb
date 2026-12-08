class Multica < Formula
  desc "Open-source managed agents platform for AI coding agents"
  homepage "https://github.com/multica-ai/multica"
  url "https://github.com/multica-ai/multica/archive/refs/tags/v0.14.2.tar.gz"
  sha256 "e435111bad066a636c8d9f7492208195efbcf0785943e392cd875a56207cf135"
  license :cannot_represent
  head "https://github.com/multica-ai/multica.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9bb74247417ca070eac941a9603c4cb0656d300b449fc91f33e3ea85f7fa8175"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9df124fce8c15932be3af457b0621a540aa3c0e906e89bdba59eea93f45c692e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9df124fce8c15932be3af457b0621a540aa3c0e906e89bdba59eea93f45c692e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "458c1e5dff27bc111d797e20ed49f142b62a88f3e2c4fa55a844e8253508f7ba"
    sha256 cellar: :any,                 x86_64_linux:  "7b6dc3a9b77cbe413fea989307d50346b50341a2cda3822e0c097fbca865c754"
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
