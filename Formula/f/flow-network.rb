class FlowNetwork < Formula
  desc "Real-time network throughput dashboard"
  homepage "https://github.com/programmersd21/flow"
  url "https://github.com/programmersd21/flow/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "ee23eb9ad53dccd98a95098d2f5abe01a96739530e6a80378d504aabf1aac125"
  license "MIT"
  head "https://github.com/programmersd21/flow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "91bc67944266164fc692554d298eeb81f48170be8ef69c7de16215f044eb1af4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "56f13eb337383e5321d316f0e2c72ca3772cb2438df6451a7937d096eb17cb38"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4ea68cc8ac192a9412784ed0550caf7837e0debf9aefd02acaa6ac2be627ee2a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b2bf002b31a07a59198575311d70031057b5c99d03f112353185800d78725cf2"
    sha256 cellar: :any,                 x86_64_linux:  "b412285e4df56af96ee72e82a70f690bb8dbd769167d57467476af3c9f4c3b29"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/flow"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flow-network --version")
    output = JSON.parse(shell_output("#{bin}/flow-network --json --refresh 10ms"))
    assert_equal "ok", output.fetch("status")
    assert_operator output.fetch("download_bps"), :>=, 0
  end
end
