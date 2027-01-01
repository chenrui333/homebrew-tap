class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.170.tar.gz"
  sha256 "96488eada4bc195843e2aadb69e1219af2526e0f2928e288161d861ea0eb6448"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6ffe24f59d04eb4a3701f27e9aa1fdca48049e70023911a88f9ebdcbf8164974"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e92dfaa1ffb19724680f79587b4b9325275048ebb272b8cad0e224ace5f94507"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b8ce850fd9512174d28278a0d42d35c361265bf6fa49861e58e69f51adee4154"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bd01f169e6242af3dcb71c130def0a0ede520ed343172d200d0664c936e307ec"
    sha256 cellar: :any,                 x86_64_linux:  "ff39c63898ed4313245b47d240e3eec3d193109ca6d9ef8a9c415e46fa89aacb"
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
