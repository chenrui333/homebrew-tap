class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.145.tar.gz"
  sha256 "7c6ed01999a18386e38244f5101a788033019efc2f6bbfbb32adda8e70184db3"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b542111e474dc845445ada130f07fa1c6913d045fcdee0924c861070f308e601"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c5f8775170e3c141ee2941a2c48e4696825ca3b20a94874fa9a083094aa1fc52"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "80f5e5eb6b301f0038063e890fbff588f66b86b28de1bec2942c0b453025e25a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "852e5f0b83a1d78ccaa02f3cf39984beec1a98e01186efe38933693dd5c8d0e1"
    sha256 cellar: :any,                 x86_64_linux:  "22983d0d6923829a9f613e72ddb95dc1af3c608abd237d9ee7233c0d7e02aa3b"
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
