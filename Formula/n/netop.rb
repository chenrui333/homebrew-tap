class Netop < Formula
  desc "Terminal network traffic monitor with BPF filter rules"
  homepage "https://github.com/ZingerLittleBee/netop"
  url "https://github.com/ZingerLittleBee/netop/archive/refs/tags/v0.1.4.tar.gz"
  sha256 "c860c0b0fa906276e6563c338dc2d8b1b2866a334dc0bf7c640549bab30085c4"
  license "MIT"
  head "https://github.com/ZingerLittleBee/netop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1e4a80486e12c7079a003c747a8950f0b53e340b3be98e7174198c5e0415b9ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d90bc1f280ded8d993d5ffc51c1800a94ae9aa225f536927107162db708a8022"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "481d59c68b7d67e6e85bb16af8e6d7d5245e6be3fbae919e94d43cc8564de4b7"
    sha256 cellar: :any,                 arm64_linux:   "165744993bba8a2de264b1d54ddfdd33e69c7e81783891ac0e5dc82e724c1d83"
    sha256 cellar: :any,                 x86_64_linux:  "f76b654251fc14bf6f9e6b4db14c439c339fc2d6ab2e48169c0482562c95cf9c"
  end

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
