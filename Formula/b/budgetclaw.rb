class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.157.tar.gz"
  sha256 "4fed76b1fc4d76fade5ca0c7ce3e3718452280eb1eebbb3995837e0044de245c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3951874c4435574c931c95a34a443911ab5869de0c3c6ca4525d4bb9cbd1ca83"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9a7c9389013536979b181f4f83644d9ac7a6bee8071bb413955f77afc046e306"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1a9a73dd752b76848d130502713e4c0a6c15a0507f37a26ce16a74cf6c894f59"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a36be2d432416b53c2fbdc10bef8fd6026bcab16ec5e8f0bb314a0357ed3710f"
    sha256 cellar: :any,                 x86_64_linux:  "dfa9348665ec9b82231228d776d9becda5361ed86630cd0f6c763d7728c52361"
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
