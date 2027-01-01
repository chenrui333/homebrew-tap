class TcpingGo < Formula
  desc "Ping TCP, UDP and HTTP(S) targets and report latency, failures and uptime"
  homepage "https://github.com/pouriyajamshidi/tcping"
  url "https://github.com/pouriyajamshidi/tcping/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "039eb0b5d366bfcbc048a53ff1e807aca7c9a7d24b60633555d2c67682ceac17"
  license "MIT"
  head "https://github.com/pouriyajamshidi/tcping.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "695b1dfaa2cbfd8fd6b1efe0173c3d7febcb5c101708c1d052238af38ec4f830"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a1ca2d66524cdef5f4d3d88c358827cb550cb9807bdb1fd313ba736de65b101d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a1ca2d66524cdef5f4d3d88c358827cb550cb9807bdb1fd313ba736de65b101d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "65660d52fc796e7ffaab0cd24b329f312208f3800d5236be8a289be6c9674c31"
    sha256 cellar: :any,                 x86_64_linux:  "0727eea50669c32869fdc425ef2ce1d3ae877062fa76221c47f611ac09337ef1"
  end

  depends_on "go" => :build

  conflicts_with "tcping", because: "both install `tcping` binaries"

  # The test probes a loopback listener.
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w", output: bin/"tcping"), "./cmd/tcping"

    generate_completions_from_executable(bin/"tcping", "--completions")
  end

  test do
    require "socket"

    assert_match version.to_s, shell_output("#{bin}/tcping --version")

    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    output = shell_output("#{bin}/tcping --no-color -c 2 -i 0.1 127.0.0.1 #{port}")
    assert_match "TCP_conn=2", output
    assert_match "2 TCP probes sent to port #{port}, 0.00% failed", output
  ensure
    server&.close
  end
end
