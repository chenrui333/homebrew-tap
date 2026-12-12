class FlowNetwork < Formula
  desc "Real-time network throughput dashboard"
  homepage "https://github.com/programmersd21/flow"
  url "https://github.com/programmersd21/flow.git",
      tag:      "v1.2.0",
      revision: "ce3fd47e5b07d965184ae59840673c23626d253b"
  license "MIT"
  head "https://github.com/programmersd21/flow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7c1e6a3b0349faa0952e9c56aa416b9d60b3de8219c51375f0401c26d2a90994"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "eebc9c365fc913573a6b58479be54687ed209dc28a88a5bc0af64390f8fa250c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5405c5a519223f73ea661bfcf1bcded2ab6a11a5bf93365c5dc4c6f226cd1c1a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f0ddef2a8984ea3cf5123fc2eac4392b063d548bdfc4d9eee9b772d7ffa5932c"
    sha256 cellar: :any,                 x86_64_linux:  "8ebb4577e569b581375d7cd39860e4012c020d5e0fa6d52ac0cf1088779e1ebe"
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
