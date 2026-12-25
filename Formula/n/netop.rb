class Netop < Formula
  desc "Terminal network traffic monitor with BPF filter rules"
  homepage "https://github.com/ZingerLittleBee/netop"
  url "https://github.com/ZingerLittleBee/netop/archive/refs/tags/v0.1.4.tar.gz"
  sha256 "c860c0b0fa906276e6563c338dc2d8b1b2866a334dc0bf7c640549bab30085c4"
  license "MIT"
  head "https://github.com/ZingerLittleBee/netop.git", branch: "main"

  depends_on "rust" => :build

  uses_from_macos "libpcap"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # The pcap crate otherwise loads libpcap at build time to detect its version.
    # 1.9.1 is the newest API level the crate knows about.
    ENV["LIBPCAP_VER"] = "1.9.1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/netop --version")

    # Capturing needs elevated privileges, so check that the libpcap error is reported.
    output = +""
    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/netop --name brewtest0") do |r, _w, pid|
      Timeout.timeout(30) do
        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("TERM", pid)
        rescue Errno::ESRCH
          nil
        end
      end
    end
    assert_match "PcapError", output
  end
end
