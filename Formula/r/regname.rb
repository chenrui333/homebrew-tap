class Regname < Formula
  desc "Mass file renamer TUI using regular expressions"
  homepage "https://github.com/linkdd/regname"
  url "https://github.com/linkdd/regname/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "4ba8a0ea79ff314880368d17bc9837ef04918f2d6352d4350d70e07583654243"
  license "MIT"
  head "https://github.com/linkdd/regname.git", branch: "main"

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
    assert_match "ERROR: No such file or directory", shell_output("#{bin}/regname missing 2>&1", 1)

    (testpath/"files").mkpath
    (testpath/"files/draft.txt").write "brew"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/regname files") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("Rename:")
        # Focus the rename field, append a suffix and apply it.
        w.write "\t.bak\r"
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

    refute_path_exists testpath/"files/draft.txt"
    assert_equal "brew", (testpath/"files/draft.txt.bak").read
  end
end
