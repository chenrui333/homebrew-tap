class Tuime < Formula
  desc "Customizable TUI clock"
  homepage "https://github.com/nthnd/tuime"
  url "https://github.com/nthnd/tuime/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "98e359afd1138405ad49da1807691d87e2a5051e37c22b01cd8c928aab7bd6bc"
  license "GPL-3.0-only"
  head "https://github.com/nthnd/tuime.git", branch: "master"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # TODO: Remove once a release sets its own crate version.
    if build.stable?
      inreplace "Cargo.toml", 'version = "0.2.0"', "version = \"#{version}\""
      inreplace "Cargo.lock", "name = \"tuime\"\nversion = \"0.2.0\"", "name = \"tuime\"\nversion = \"#{version}\""
    end

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/tuime --version")

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/tuime --font console --format homebrew") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("homebrew")
        w.write "q"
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

    assert_match "\e[?1049l", output
  end
end
