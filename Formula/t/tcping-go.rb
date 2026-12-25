class TcpingGo < Formula
  desc "Ping TCP ports and report latency, packet loss and uptime"
  homepage "https://github.com/pouriyajamshidi/tcping"
  url "https://github.com/pouriyajamshidi/tcping/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "dc736e38202236b3bd49ce9610429d2ad79937ba641f202fbf01bf75ae10515a"
  license "MIT"
  head "https://github.com/pouriyajamshidi/tcping.git", branch: "master"

  depends_on "go" => :build

  conflicts_with "tcping", because: "both install `tcping` binaries"

  # The test probes a loopback listener.
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"tcping")
  end

  test do
    require "socket"

    assert_match version.to_s, shell_output("#{bin}/tcping -v")

    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    output = shell_output("#{bin}/tcping --no-color -c 2 -i 0.1 127.0.0.1 #{port}")
    assert_match "TCP_conn=2", output
    assert_match "2 probes transmitted on port #{port} | 2 received, 0.00% packet loss", output
  ensure
    server&.close
  end
end
