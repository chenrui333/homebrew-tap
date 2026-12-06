class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.143.tar.gz"
  sha256 "421309d2e7a1b23cdc06d8f3ea82a6e52da0a48ee4156672549f86459c26bdff"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b9c4cd4cd202e8bcb5cb20bfe72852961ab4b40a52d7761d53dcd1027de04002"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c1cafebbfe112436187f76c0d6bec5738dcfd2812f01a32d9cd390fe80ebc591"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "18eced917b20987a587b8ff62b3e90d6e6f6bafd7c85f11946c2b9fb60292063"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6ec1e58bdaaa6ce077ba67f279f4a3dd25aa7ec180ee45c926c4c466931e3a84"
    sha256 cellar: :any,                 x86_64_linux:  "002c70583994f53aa0da77373e80786c0cc505d65a1a24f0a3a0f2076e879319"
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
