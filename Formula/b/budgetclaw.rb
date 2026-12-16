class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.153.tar.gz"
  sha256 "151e97331bf02ec8dfb02bfd88e0228d85358b57f4b950e491a5b6f2625a61b5"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f549478f3953f7a4b72574a70019426eb41e02f2cc1ca0a2e065e02b08639224"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a09f6dd152413e245b6d1c13b0f7f1e8552ca613b2783c31f5be3e2249cf1b1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "444ce805eae81eacdfc5edb8e33da7da6db0521dc8666f71820442916219f5a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "147b22136de4b7689b9cb4f0e36840171b2965922e126340679a8c3b5fbbbc45"
    sha256 cellar: :any,                 x86_64_linux:  "a0094e1c6def1aa6f5b3211de1b384f135d3fee33d35edad8d81cc8c57c32818"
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
