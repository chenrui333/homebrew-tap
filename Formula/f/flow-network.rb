class FlowNetwork < Formula
  desc "Real-time network throughput dashboard"
  homepage "https://github.com/programmersd21/flow"
  url "https://github.com/programmersd21/flow/archive/refs/tags/v0.4.4.tar.gz"
  sha256 "5680ba684005109c7595dd5b73928ca5e8bc121c595326f223e18b73165a49f1"
  license "MIT"
  head "https://github.com/programmersd21/flow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "390811ad2fc7d895abb61913d407d8bdf3ca34547b341ff24640998b9cbe5ec2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4fb1bedc9875ffaad2f11e52b69df711ac5c198aafa1ec05c7225b365a619786"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "34b8890ea536d2b003cab2ed4fbf0103daa552f52d1cc73c33dcf9343e148e14"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6b355d2da4fd71e02fc67e51d9c98de8f85185b68d0b3e44f7efc4eba93c4514"
    sha256 cellar: :any,                 x86_64_linux:  "04a0037078701810a7661fa170bd233bd178674f68c275b7a444aa44fa520842"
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
