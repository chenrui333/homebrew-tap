class NvMonitor < Formula
  desc "TUI, CSV logger and Prometheus exporter for NVIDIA GPU systems"
  homepage "https://github.com/wentbackward/nv-monitor"
  url "https://github.com/wentbackward/nv-monitor/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "360015a80ff6c3fc01a8759cf21747eec1c9cafaada1d963d9907ef378da92f1"
  license "MIT"
  head "https://github.com/wentbackward/nv-monitor.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bc1eaed48e3b33bf8cbaa3fdeff38b5d99cb66695817eab16afed936e412c0f8"
    sha256 cellar: :any, arm64_linux:  "76357f827f1b632b8b088180f2f826c3e6925a53067c82f86cc284c8281710af"
    sha256 cellar: :any, x86_64_linux: "ebee5e4bae846dce0aa545664bae547a92c156e9e155da492529123149b3925b"
  end

  depends_on :linux
  depends_on "ncurses"

  deny_network_access!

  def install
    system "make", "portable", "VERSION=#{version}"
    bin.install "nv-monitor"
  end

  service do
    run [opt_bin/"nv-monitor", "-n", "-p", "9101"]
    keep_alive true
  end

  test do
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/nv-monitor -v")

    log = testpath/"stats.csv"
    with_test_process bin/"nv-monitor", "-n", "-l", log.to_s, "-i", "100" do
      Timeout.timeout(30) { sleep 0.1 until log.exist? && log.readlines.length > 1 }
    end
    lines = log.read.lines
    assert_match(/^timestamp,cpu_avg_pct,/, lines.first)
    assert_operator lines.length, :>, 1
  end
end
