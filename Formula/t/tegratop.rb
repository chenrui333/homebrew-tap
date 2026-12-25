class Tegratop < Formula
  desc "TUI for monitoring NVIDIA Jetson boards"
  homepage "https://github.com/pythops/tegratop"
  url "https://github.com/pythops/tegratop/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "302cb671b028e868c2528cde44f4239a00c12c12a37fa6bfcf8216cb4fd4a412"
  license "GPL-3.0-only"
  head "https://github.com/pythops/tegratop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "499eb64e9305c31335c187d15a00db38a2eed4a1e377823810edfbb74455b021"
    sha256 cellar: :any, arm64_linux: "abc0116232009e9bdeb9f9366981d455d983fff86951f699961fafb13e47acf1"
  end

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    require "pty"
    require "timeout"

    # Values for missing Jetson hardware are left blank.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/tegratop") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("Firmware")

          w.write "q"
          break
        end
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # macOS cannot reap the child while its output is unread.
      r.close
      w.close
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        nil
      end
    end
    assert_match "Firmware", output
    assert_match(/\d+days,/, output)
    refute_match "panicked", output
  end
end
