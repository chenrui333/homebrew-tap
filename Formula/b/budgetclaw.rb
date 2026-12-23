class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.163.tar.gz"
  sha256 "2a73670ca4980f335dca84169d0f27b0234a4650e69c47ee6970a418d21ab4d0"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "47cd2210b182963831553c5eee84b960a6099cac1c021fd42ebdb36868f06c08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5e9ec0d3fa1ed895a787d04f8978ad20f40e36fd11f997ad9966cb4719fe1b1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a876f9dcf2f8cffe3b58cf0e7563a7b8f7a863a2a811b33525aaf2e868f21039"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ee3ee5ceb3b1d99a1b1dbccf321bb3600b447509ed41a84a0225c7f62f3ccb03"
    sha256 cellar: :any,                 x86_64_linux:  "c0caf38951d23264acb86984f9d83ea41148750e77627d70aec2223325e0e988"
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
