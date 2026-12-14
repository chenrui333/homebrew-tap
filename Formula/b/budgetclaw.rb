class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.151.tar.gz"
  sha256 "c730aba88bfa39aef9c71d0a7cf9d7026ec8c643013ae7aaaa92b8f0f82738b0"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0d73236d5afef33ac502cb8915a047144fd7cd7f75671ba823c948f9e0928d60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1f3761bf9f3f3892b174779d73646f543c4bb980ef2e51ad076e01346d902348"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6daf9bca6cc76bd5509252d4b53858cf4b1c674c16ff528413f7db8628c8e1d2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b0155594af6676245cc32ad5af59feaa3301331e44b2709e6f06f21beb335f67"
    sha256 cellar: :any,                 x86_64_linux:  "855b76673e533dfee087011453883a0d1c576e02959b9f9ad7a737d324d23fef"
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
