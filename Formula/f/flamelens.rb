class Flamelens < Formula
  desc "Interactive flamegraph viewer in the terminal"
  homepage "https://github.com/YS-L/flamelens"
  url "https://github.com/YS-L/flamelens/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "17101e6cb4c8e50cecfd4a31ea34bcfc076a78befdc6d37e753539a802598b71"
  license "MIT"
  head "https://github.com/YS-L/flamelens.git", branch: "main"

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

    assert_match version.to_s, shell_output("#{bin}/flamelens --version")

    (testpath/"profile.txt").write <<~EOS
      main;brew_compute 20
      main;brew_render 10
    EOS
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/flamelens profile.txt") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("brew_render")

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
    assert_match "brew_compute", output
    assert_match "brew_render", output
    refute_match "panicked", output
  end
end
