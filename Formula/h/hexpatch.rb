class Hexpatch < Formula
  desc "Binary patcher and hex editor with a terminal user interface"
  homepage "https://etto48.github.io/HexPatch/"
  url "https://github.com/Etto48/HexPatch/archive/refs/tags/v1.13.2.tar.gz"
  sha256 "5399811ba7ea435d450698243319bd7844a9442300f43a5e384106bdd0f3b652"
  license "AGPL-3.0-only"
  head "https://github.com/Etto48/HexPatch.git", branch: "master"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "keystone"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "use_system_keystone")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/hex-patch --version")

    (testpath/"sample.bin").binwrite [0x00, 0xDE, 0xAD, 0xBE, 0xEF].pack("C*")
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/hex-patch sample.bin") do |r, w, pid|
      read_screen = lambda do
        output << r.readpartial(4096)
        # Clearing the screen, also on exit, waits for the cursor position.
        w.write "\e[1;1R" while output.sub!("\e[6n", "")
      end
      Timeout.timeout(30) do
        read_screen.call while output.exclude?("EF")
        w.write "\u0003"
        loop { read_screen.call }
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
    assert_match(/DE.*AD.*BE.*EF/m, output)
    refute_match "panicked", output
  end
end
