class NvMonitor < Formula
  desc "TUI, CSV logger and Prometheus exporter for NVIDIA GPU systems"
  homepage "https://github.com/wentbackward/nv-monitor"
  url "https://github.com/wentbackward/nv-monitor/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "360015a80ff6c3fc01a8759cf21747eec1c9cafaada1d963d9907ef378da92f1"
  license "MIT"
  head "https://github.com/wentbackward/nv-monitor.git", branch: "main"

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
    assert_match version.to_s, shell_output("#{bin}/nv-monitor -v")

    log = testpath/"stats.csv"
    with_test_process bin/"nv-monitor", "-n", "-l", log.to_s, "-i", "100" do
      sleep 3
    end
    lines = log.read.lines
    assert_match(/^timestamp,cpu_avg_pct,/, lines.first)
    assert_operator lines.length, :>, 1
  end
end
