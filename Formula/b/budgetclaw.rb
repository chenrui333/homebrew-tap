class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.140.tar.gz"
  sha256 "adcd8f5ff1c5dfb2c39950fc8152e99c20b0658f47e827c0166495fc0ae6790b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c70f761d8eb6acb979b3b4d4764e8577fbcde2d2c0172fe3a5a195f3c75581d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9f0ff15e11a0d9d05a33308b368478aeb1ba74f274cce6c10486da4f33e2adc8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4051672f270e1b9406624e61c2bfb88a7ee43096b7baae5a382df0323630bc9f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a63aadca13b3b8737a60530ef002688f6095d5ececd37997fb1bb997a88dae6e"
    sha256 cellar: :any,                 x86_64_linux:  "05bd14d0c284a49c3ef54a2aa4054c2e9f96a029ee07684149b961daa48f7c3e"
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
