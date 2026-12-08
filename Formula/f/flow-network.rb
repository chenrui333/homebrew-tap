class FlowNetwork < Formula
  desc "Real-time network throughput dashboard"
  homepage "https://github.com/programmersd21/flow"
  url "https://github.com/programmersd21/flow/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "3673aef1d3bb28e0a8c28dfe5d3f09ea47b247f75cffa61c942e36baa0b35df8"
  license "MIT"
  head "https://github.com/programmersd21/flow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "28049d0166d98c549fa562bf98302ee1462b167cd7c3167eb05bce2ef474aea7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "163b96107028bbfe2aaeb34c01b758190d26aec65206107e9e1b5a02aa9be5c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e35100c6b89e1067a9a90230f58c51f096eb084d322e3f244def7bf66caa9583"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "075376b9d4ff69879288e5d757da9e21f1350fa2f2977fa6fa2c2646e7b904d6"
    sha256 cellar: :any,                 x86_64_linux:  "e86d2d465d5e6d82a1d16d901f7b9e11aa601ef2df6297429cb827ce021384d9"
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
