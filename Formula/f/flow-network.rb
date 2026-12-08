class FlowNetwork < Formula
  desc "Real-time network throughput dashboard"
  homepage "https://github.com/programmersd21/flow"
  url "https://github.com/programmersd21/flow/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "3673aef1d3bb28e0a8c28dfe5d3f09ea47b247f75cffa61c942e36baa0b35df8"
  license "MIT"
  head "https://github.com/programmersd21/flow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ab87eb59df10d767658532db24db5e4b866d3c07c8ff20e1e52cd8b374902d1e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c9f4fed98754bfcaef9c472b5fa0db31b7c6566de4d4ee73969f52c2f7b85afa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "106519dc8323a23c7d5b12c8a7fbbfb6945589872fd63a57414dc263906b576f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f26e1be2a4fb52c19fce3f05fd9f2c9532246549927320e0bbee1885b9722d8a"
    sha256 cellar: :any,                 x86_64_linux:  "1723a9762297de0f06318d322118a586d822b83538e0128ad89781a31cd6ffb2"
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
