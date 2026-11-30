class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.135.tar.gz"
  sha256 "fd745e6efe1c35ad5918f5cea73dd3af292578a938c9ec5939d3fd7bd7bc35d2"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3037749014c3e30278902db042699fa8777b644a73d4a09726a9a29296e9036c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "993938e70cbe89da860581fe66bd9e2e16a28a7cd88cab3311c8325f07e4b360"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "daee139338c7c813dce4dfd0b1ef60c9b0693ed9d6412264cc299bb3f04668b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ede32abc156377c78b905c3ee00b3c2c01aa0f6af1ab404258e70a31d4df9b04"
    sha256 cellar: :any,                 x86_64_linux:  "3c0325f494cf41ae8026930fc3a4e9fe93f8ee62f58110241fa159b034cad0a3"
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
