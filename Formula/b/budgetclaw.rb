class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.164.tar.gz"
  sha256 "20d467c1f7cadc5ee054762fe61b8d5e1bdbaedc1416041d9f715a586bf824dc"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "580be5eb1c26d2d1ca94450d75efe6dbad735f207d9c19c062b284c8f4342a49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "787472df04163996880105eaf752d0835a404aa2d8f30f2eb43476fbd154b411"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c3d991d7e84cd4e9ff4df649a386a48dd6db66fedd367157b455f16b88838b55"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "40dd44e8e4af9e6d94270a4d3eabb90c6dc51f8b02013dee61ab2d53e173c242"
    sha256 cellar: :any,                 x86_64_linux:  "19f2f7ac4c2c73bd5f32cf81ed57b72faf106717c3ac64c4379c0f9d38e41234"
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
