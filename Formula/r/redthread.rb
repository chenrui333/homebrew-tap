class Redthread < Formula
  desc "Sticky-note pegboard TUI"
  homepage "https://github.com/B33pBeeps/redthread"
  url "https://github.com/B33pBeeps/redthread/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "9f252d295ba396df1679d916ab21e3128145c26151df040d67744f2d8e0be58b"
  license "MIT"
  head "https://github.com/B33pBeeps/redthread.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/redthread"
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # The `screen` terminal type skips the background color query, which nothing would answer here.
    output = +""
    PTY.spawn({ "TERM" => "screen-256color", "XDG_DATA_HOME" => testpath.to_s }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/redthread --theme light") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("\e[?1049h")

          w.write "q"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # macOS cannot reap a child with unread PTY output, so close both ends first.
        r.close
        w.close
        Process.wait(pid)
      end
    end
    notes = JSON.parse((testpath/"redthread/notes.json").read)
    assert_equal "light", notes["theme"]
    refute_empty notes["boards"]
  end
end
