class Vy < Formula
  desc "Explore and query JSON and YAML in the terminal"
  homepage "https://vy.ynqa.dev"
  url "https://github.com/ynqa/vy/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "b4a24b843a8794a8564a3d56dad40d014d15af20bca111db7f5f77c91c655d93"
  license "MIT"
  head "https://github.com/ynqa/vy.git", branch: "main"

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

    assert_match version.to_s, shell_output("#{bin}/vy --version")

    assert_match "No such file or directory", shell_output("#{bin}/vy missing.json 2>&1", 1)

    (testpath/"doc.json").write '{"name": "homebrew", "count": 2}'
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/vy doc.json > selected.json") do |r, w, pid|
      Timeout.timeout(30) do
        # Answer the cursor position query, then print one value and exit.
        output << r.readpartial(4096) until output.include?("\e[6n")
        w.write "\e[1;1R"
        sleep 2
        w.write ":"
        sleep 1
        w.write "\u0015print @0 .name"
        sleep 1
        w.write "\r"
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
      # Unread output blocks reaping on macOS until both ends are closed.
      r.close
      w.close
      Process.wait(pid)
    end

    assert_equal "\"homebrew\"\n", (testpath/"selected.json").read
  end
end
