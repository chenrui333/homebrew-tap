class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.140.tar.gz"
  sha256 "adcd8f5ff1c5dfb2c39950fc8152e99c20b0658f47e827c0166495fc0ae6790b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e581da1f8b30ecfa25727209bddf745b28b8ace76f74f94fcfb20f0cb10b9513"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6043a1e93c660b8b2a823ec7140f4eb175ed707c1a5a50335c832fc59fab63fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b678c0e53f068a99687e5035a8b14d4a845bd2d34ea18c95a94698c425cea285"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c24929b377811361b4e5ea4d086dd5fa452e88ee441641a2cff2de815d738f18"
    sha256 cellar: :any,                 x86_64_linux:  "fd856a52fc65a58e2dd7dc116440c14927dd6f7c1f263014b964f8077ca9a777"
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
