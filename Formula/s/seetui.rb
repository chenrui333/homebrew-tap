class Seetui < Formula
  desc "TUI for browsing systemd service logs with Vi motions"
  homepage "https://github.com/NustyFrozen/SEE"
  url "https://github.com/NustyFrozen/SEE/archive/refs/tags/0.1.7.tar.gz"
  sha256 "2e1b82a5dc74df72a61d2ad4c1d117d8f1789472c88b3896dc80f5d84d703655"
  # The LICENSE file is GPL-3.0, although Cargo.toml declares AGPL-3.0.
  license "GPL-3.0-only"
  head "https://github.com/NustyFrozen/SEE.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "725bba73aeeaa6a67634005f2b5a8bfea2d040932bf063d903404ed75640ae35"
    sha256 cellar: :any, arm64_linux:  "f5df90f35005152b25a36358c290081894e3c57d4fe779ff266f239b8b342b6b"
    sha256 cellar: :any, x86_64_linux: "ba697c6a1ec17541ce7b0e4ab92b599affb45b28c843ee7a862469a2ecc96aa6"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux
  depends_on "systemd"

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

    assert_match version.to_s, shell_output("#{bin}/seetui --version")

    (testpath/"bin/journalctl").write <<~SH
      #!/bin/sh
      echo homebrew.service
    SH
    (testpath/"bin/journalctl").chmod 0755

    env = { "TERM" => "xterm-256color", "PATH" => "#{testpath}/bin:#{ENV.fetch("PATH")}" }
    output = +""
    PTY.spawn(env, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/seetui") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("homebrew.service")
        w.write "\u0011"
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
      Process.wait(pid)
    end

    assert_match "homebrew.service", output
    assert_match "\e[?1049l", output
    refute_match "panicked", output
  end
end
