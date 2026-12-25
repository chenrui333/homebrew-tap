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

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "729bf30eba78636311ac41befb45b61d0340c40a049f6fb5aac9d44d037b609e"
    sha256 cellar: :any, arm64_linux:  "7636d0670b2e2663fa72f708036fc514afd37295b74b3debb7a88f5bd3c31f7c"
    sha256 cellar: :any, x86_64_linux: "ad51c92af89f0f8e3db06f7ba1ddb43aba7af9d1a702f6eb288c1cb59fb0d695"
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
