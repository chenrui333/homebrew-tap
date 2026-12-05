class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.142.tar.gz"
  sha256 "d22f22f3dc828580e3020715bbe52be256fa6da68d3e7e04b522471470da329c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ec136214292b40619e05ae7ec41b24c106b2726a51623bcf5f156062b8334992"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2c8bd21b08246b6540577a549f8734248d1f47e6ca72bb70e265d5112213a61d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "aba1258fab4b0f2b7d33dbbe8341c33402d629dcf3753a0ad901f7ed21d0a78a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "97106fee1fecb16b5cd6172e780448ca2c5a89a6bce43dc8daec0e620babd555"
    sha256 cellar: :any,                 x86_64_linux:  "455b8c851ab082b9ebaad9c6b163350a1487a2ab4e763c8c5ce5f89c3ce20e31"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/RoninForge/budgetclaw/internal/version.version=#{version}
      -X github.com/RoninForge/budgetclaw/internal/version.commit=HEAD
      -X github.com/RoninForge/budgetclaw/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/budgetclaw"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/budgetclaw version")
    assert_match "No activity tracked yet", shell_output("#{bin}/budgetclaw status")
  end
end
