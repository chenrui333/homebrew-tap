class Wiper < Formula
  desc "Disk usage analyzer and cleanup TUI"
  homepage "https://github.com/ikebastuz/wiper"
  url "https://github.com/ikebastuz/wiper/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "3b2476ca224b90746aa788e679ec061cf3cfff67db3c3fbcd806bd58da38504c"
  license "MIT"
  head "https://github.com/ikebastuz/wiper.git", branch: "master"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"data").mkpath
    (testpath/"data/homebrew.txt").write "brew"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/wiper data") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("homebrew.txt")
        w.write "q"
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
      # macOS cannot reap a killed child while its PTY output is unread.
      r.close
      w.close
      Process.wait(pid)
    end

    assert_match "homebrew.txt", output
    refute_match "panicked", output
  end
end
