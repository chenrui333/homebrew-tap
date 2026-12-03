class FlowNetwork < Formula
  desc "Real-time network throughput dashboard"
  homepage "https://github.com/programmersd21/flow"
  url "https://github.com/programmersd21/flow/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "13bf8e4c1a32b0f08a62ba5d256fbc54c62229a6b6b73ae93aa4426d90263f20"
  license "MIT"
  head "https://github.com/programmersd21/flow.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "12750b2d0588149332c36fdb47b336f9a7f843089cee4a5f6b1bf0ddb8baf6de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2aba16d406c6090e525434dc93f17e0397477ca8a28c498b08b71fe9488fd563"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d840954e90802e84e3c905b0d769000442cba24244ad6ee0bcf20361dc540864"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "545d537e52ef7ca15a7e584f94a689bdf46c6763117719475c9fb84507ddc528"
    sha256 cellar: :any,                 x86_64_linux:  "7908b73ce7a4b2b350897d77ac3727ce0f34d3b603229b7c221ed3bb705a1793"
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
