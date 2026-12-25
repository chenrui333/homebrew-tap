class Tukai < Formula
  desc "Terminal-based touch typing application"
  homepage "https://github.com/hlsxx/tukai"
  url "https://github.com/hlsxx/tukai/archive/refs/tags/v0.2.3.tar.gz"
  sha256 "d14ab87bfdfb8312cd12c6f671486ae0afde0036441cf0d1df0f425f7278d9bd"
  license "MIT"
  head "https://github.com/hlsxx/tukai.git", branch: "master"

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

    # The version is only shown in the title of the interface.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/tukai") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("Transparent")

          w.write "\u0003"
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
    assert_match "v#{version}", output
    assert_match "Transparent", output
    refute_match "panicked", output
  end
end
