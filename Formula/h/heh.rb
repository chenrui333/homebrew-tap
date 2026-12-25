class Heh < Formula
  desc "Terminal UI to edit bytes by the nibble"
  homepage "https://github.com/ndd7xv/heh"
  url "https://github.com/ndd7xv/heh/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "d76085b66ae05621d546000922a6dde581ac6d3df616c0682d6f47ec0a6f32a7"
  license "MIT"
  head "https://github.com/ndd7xv/heh.git", branch: "main"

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

    (testpath/"data.bin").write "brew"

    # heh refuses to run, even for `--version`, unless stdout is a terminal.
    run_heh = lambda do |args|
      output = +""
      PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/heh #{args}") do |r, _w, pid|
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
      output
    end

    assert_match version.to_s, run_heh.call("--version")
    assert_match "The specified offset (16) is too large! (must be less than 4)",
                 run_heh.call("--offset 0x10 data.bin")
  end
end
