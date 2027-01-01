class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.170.tar.gz"
  sha256 "96488eada4bc195843e2aadb69e1219af2526e0f2928e288161d861ea0eb6448"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dca6fdb17f272c4ae702a9ec64cbc291f6a9466a3b7447cf7825d2f1b0b1c732"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1079f31c55e165a08ba166914e1e5c90584193a78a502fb3b8a7aeff2e7df7e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c008c63b7211c9ad955b8228cba51d31e8ecc123949ccebf44e7311c389101ce"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0472390614c7005019f6bad276dca4a9778d57aca306e286f1fd25ffff167f96"
    sha256 cellar: :any,                 x86_64_linux:  "73b9d6308605056c86c2f2581b0cb30716895e90426fbb176a5871691277656e"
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
