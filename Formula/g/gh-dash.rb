class GhDash < Formula
  desc "Terminal UI for GitHub"
  homepage "https://github.com/dlvhdr/gh-dash"
  url "https://github.com/dlvhdr/gh-dash/archive/refs/tags/v4.27.0.tar.gz"
  sha256 "d2271ac65fd2719d080560e1b5a86804f6095b903ec62beaf5fea213838ec156"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d25d7c23ff94b95805e06777b94b27ef08cd0f011c43a4d293be4988d45e05fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "28b53e95b78fcf65a3706f5f79463e43f59df4898d3f048ac50945bdf85c8326"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "28b53e95b78fcf65a3706f5f79463e43f59df4898d3f048ac50945bdf85c8326"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2501ddd2dcc92f3c81498a3a0379e286a580b13357e07a44176302755e5f0bd8"
    sha256 cellar: :any,                 x86_64_linux:  "9c0c2358db37111522ef3ea51da0c2e4acc90aa6694fb65f73c55a35db2072e5"
  end

  depends_on "go" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s
      -w
      -X github.com/dlvhdr/gh-dash/v4/cmd.Version=#{version}
      -X github.com/dlvhdr/gh-dash/v4/cmd.Commit=Homebrew
      -X github.com/dlvhdr/gh-dash/v4/cmd.Date=unknown
      -X github.com/dlvhdr/gh-dash/v4/cmd.BuiltBy=Homebrew
    ]

    system "go", "build", *std_go_args(ldflags:, output: bin/"gh-dash")
  end

  test do
    output = shell_output("#{bin}/gh-dash one two 2>&1", 1)
    assert_match "Accepts at most 1 arg(s)", output
    assert_match version.to_s, shell_output("#{bin}/gh-dash --version")
  end
end
