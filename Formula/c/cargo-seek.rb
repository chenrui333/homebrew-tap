class CargoSeek < Formula
  desc "TUI for searching, adding and installing Cargo crates"
  homepage "https://github.com/tareqimbasher/cargo-seek"
  url "https://github.com/tareqimbasher/cargo-seek/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "19661d60ca105a0ebc65df35255f9a00aece58784f41d25fbe193f8c7e48a7ea"
  license "MIT"
  head "https://github.com/tareqimbasher/cargo-seek.git", branch: "main"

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

    ENV["CARGO_SEEK_CONFIG"] = testpath/"config"
    ENV["CARGO_SEEK_DATA"] = testpath/"data"
    assert_match version.to_s, shell_output("#{bin}/cargo-seek --version")

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/cargo-seek") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("SYMBOLS:")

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
    assert_match "SYMBOLS:", output
    refute_match "panicked", output

    (testpath/"config/config.toml").write "styles = [\n"
    output = shell_output("#{bin}/cargo-seek 2>&1", 1)
    assert_match "config.toml", output
    refute_match "This is a bug", output
  end
end
