class SystemdManagerTui < Formula
  desc "TUI for managing systemd services, unit files and logs"
  homepage "https://github.com/matheus-git/systemd-manager-tui"
  url "https://github.com/matheus-git/systemd-manager-tui/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "e9e3672a70b535b713abd2d5e01c65b0b2e0b2a51167508c8fd420bd1145e29e"
  license "MIT"
  head "https://github.com/matheus-git/systemd-manager-tui.git", branch: "main"

  # Older `v1.0x` tags sort above the current releases.
  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "rust" => :build
  depends_on :linux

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

    assert_match version.to_s, shell_output("#{bin}/systemd-manager-tui --version")

    # Point the client at a missing bus so that it exits instead of using a host systemd.
    env = { "TERM" => "xterm-256color", "DBUS_SYSTEM_BUS_ADDRESS" => "unix:path=#{testpath}/bus" }
    output = +""
    PTY.spawn(env, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/systemd-manager-tui --no-notifications") do |r, w, pid|
      Timeout.timeout(30) do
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
      r.close
      w.close
      Process.wait(pid)
    end

    # Entering the alternate screen shows that the TUI itself started.
    assert_match "\e[?1049h", output
    assert_match "No such file or directory", output
    refute_match "panicked", output
  end
end
