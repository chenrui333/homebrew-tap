class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.160.tar.gz"
  sha256 "52b40b3d37fa0115c7251824e0803d59d3c712bac4e548a770f9d77f0cb38436"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b3509d144e43d632ea06984aca637fe4d83d24fa241dd386f9af60560e9054cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "74dd4ae2e195e839109e75fca5018665d496a9fa820eacd416f6936d9f7b30ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ac7b3a22d90ed17707baaa969413fc73f72a1540823e939d0fb2f306a2239c0c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5c011caa74ef858f3e7810eaae34b8e4bcb2f0549f431264bd7c2ab6935732e7"
    sha256 cellar: :any,                 x86_64_linux:  "646dc01de8fd4bcbbfd162eafdc285f79354a0da3bd47fa4006b260ff23569a1"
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
