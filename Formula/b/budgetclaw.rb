class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.149.tar.gz"
  sha256 "d843e4172f104439372c7b2b4d076a3b09bf7d7ad6f9d8d1723b40a4cefffbcf"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4c6a3a9f444d487de3404e18828fa69a2001bbdc05bd233e722cc3a557f8321f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d2dbd24b0e45797c2fd41a3d122b5d7ebd523b302d191985b4a0eaf03382d0f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e3127a52bf0f0ae1e4febb77d38dcda4f65272043013b1c189ed85655a8af279"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "97bc033cac2ffaa58573d84dc28aa95747d906b709c8595a8be1bf86a84f63f4"
    sha256 cellar: :any,                 x86_64_linux:  "9044effdd0686882e6ff6a7b224439f6a3df3d50cce77a4c7786189325342315"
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
