class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.150.tar.gz"
  sha256 "87992a99557e9a64eb18db78ddb1d077e5fb6a968a98c67ab73563cb584c9593"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c2af8b063c075273594832aa98000e08bdddc28480747229b13467410585f63b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2181626d0ced0d8e979d59db63b2a03ae3492361bdbe5b07e31e9136bcb6509c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f4f2f39c99cf56d44578d156b175b46c3b816a454526e30b23ea82312b9ac05e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3c0a53a3aa77907c885fafb4713df1add3da4b2d5cd2d68dec228e07fe1cc801"
    sha256 cellar: :any,                 x86_64_linux:  "f52703643b8ca3c2742f77eaa056a448e2fdcfe39edc8dadb822e7582e5310d2"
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
