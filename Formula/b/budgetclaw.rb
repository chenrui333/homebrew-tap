class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.159.tar.gz"
  sha256 "338998da4593d4c8210dfe8be59ae717f2e4839b062c2f87b09677a4666d7679"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1dc00e6057b0404259984e01b35348ce6c7dbbe76070bb707e1ce717964ddd10"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ab9ba7e380e74d6667416e417f9e4c06008c4e62f1d6a401fa588a06a8faccd6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f50a80761058048f66b073548908ee6942b8d19b0bd987e74d13637f36a4c116"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cfc47f5c7c8dde1a69590d064f025140375a6c5d5c9d9bd19405887a002b4bc8"
    sha256 cellar: :any,                 x86_64_linux:  "2cd5cc9bba95e5ed8f9b23af42475232500ea646ffc0e1878a0355f79af791c8"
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
